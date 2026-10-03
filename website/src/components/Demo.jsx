import { useCallback, useLayoutEffect, useRef, useState } from 'react'
import gsap from 'gsap'
import Print, { Scene, Stamps } from './Print'
import { PHOTOS, formatMB } from '../data'
import { revealOnScroll, prefersReducedMotion } from '../lib/reveal'
import './Demo.css'

const REST = [0, -3, 3.4]
const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v))
const vibrate = (pattern) => {
  try {
    navigator.vibrate?.(pattern)
  } catch {
    /* not supported */
  }
}

// Same rules as the app's SwipeController: follows the pointer, tilt depends on
// where you grabbed it, commits past ~30% width or on a flick, springs back otherwise.
export default function Demo() {
  const root = useRef(null)
  const stage = useRef(null)
  const topRef = useRef(null)
  const drag = useRef(null)
  const busy = useRef(false)
  const entering = useRef(null)

  const [index, setIndex] = useState(0)
  const [history, setHistory] = useState([])

  const done = index >= PHOTOS.length
  const visible = PHOTOS.slice(index, index + 3)
  const queue = history.filter((h) => h.decision === 'delete').map((h) => h.item)
  const kept = history.length - queue.length
  const queuedMB = queue.reduce((sum, p) => sum + p.size, 0)

  const width = () => topRef.current?.offsetWidth ?? 280
  const threshold = () => Math.max(70, width() * 0.3)

  // drag progress -> css vars (stamps on the card, glow + buttons on the stage)
  const paint = (progress) => {
    const el = topRef.current
    const p = clamp(progress, -1.5, 1.5)
    const strength = clamp((Math.abs(p) - 0.1) / 0.7, 0, 1)
    el?.style.setProperty('--pk', p > 0 ? strength : 0)
    el?.style.setProperty('--pd', p < 0 ? strength : 0)
    stage.current?.style.setProperty('--gk', clamp(p, 0, 1))
    stage.current?.style.setProperty('--gd', clamp(-p, 0, 1))
  }

  const commit = useCallback((decision) => {
    const item = PHOTOS[index]
    setHistory((h) => [...h, { item, decision }])
    setIndex((i) => i + 1)
    busy.current = false
  }, [index])

  const fly = useCallback(
    (dir, { fromButton = false, vx = 0 } = {}) => {
      const el = topRef.current
      if (!el || busy.current) return
      busy.current = true
      vibrate(dir > 0 ? 8 : [12, 30, 8])
      el.classList.add('is-active')

      const reduced = prefersReducedMotion()
      const speed = Math.max(Math.abs(vx), 1.6) // px per ms
      const distance = width() * 1.5
      const tl = gsap.timeline({
        onComplete: () => {
          paint(0)
          commit(dir > 0 ? 'keep' : 'delete')
        },
      })
      if (fromButton) tl.to(el, { [dir > 0 ? '--pk' : '--pd']: 1, duration: 0.14 })
      if (reduced) {
        tl.to(el, { opacity: 0, x: dir * 40, duration: 0.18 })
      } else {
        tl.to(el, {
          x: dir * distance,
          y: '+=70',
          rotation: `+=${dir * 26}`,
          duration: clamp(distance / speed / 1000, 0.22, 0.45),
          ease: 'power2.in',
        })
      }
    },
    [commit],
  )

  const undo = useCallback(() => {
    if (busy.current || !history.length) return
    const last = history[history.length - 1]
    entering.current = last.decision === 'keep' ? 1 : -1
    vibrate([6, 40, 6])
    setHistory((h) => h.slice(0, -1))
    setIndex((i) => i - 1)
  }, [history])

  // undo: bring the card back from the side it left
  useLayoutEffect(() => {
    const dir = entering.current
    const el = topRef.current
    entering.current = null
    if (!dir || !el) return
    if (prefersReducedMotion()) return
    el.classList.add('is-active')
    gsap.fromTo(
      el,
      { x: dir * width() * 1.3, y: -10, rotation: dir * 18, [dir > 0 ? '--pk' : '--pd']: 1 },
      {
        x: 0,
        y: 0,
        rotation: 0,
        '--pk': 0,
        '--pd': 0,
        duration: 0.6,
        ease: 'back.out(1.25)',
        onComplete: () => {
          gsap.set(el, { clearProps: 'transform' })
          el.classList.remove('is-active')
        },
      },
    )
  }, [index])

  useLayoutEffect(() => {
    const ctx = gsap.context(() => {
      revealOnScroll('.demo__head > *, .demo__stage, .demo__panel', {
        trigger: root.current,
        stagger: 0.08,
      })
    }, root)
    return () => ctx.revert()
  }, [])

  // ---- pointer handling ----

  const onPointerDown = (e) => {
    const el = topRef.current
    if (!el || busy.current || e.button > 0) return
    el.setPointerCapture(e.pointerId)
    gsap.killTweensOf(el)
    el.classList.add('is-active')
    const rect = el.getBoundingClientRect()
    drag.current = {
      sx: e.clientX,
      sy: e.clientY,
      dx: 0,
      dy: 0,
      lastX: e.clientX,
      lastT: performance.now(),
      vx: 0,
      grab: e.clientY - rect.top < rect.height / 2 ? 1 : -1,
      armed: false,
    }
    gsap.to(el, { scale: 1.03, duration: 0.18, ease: 'power2.out' })
  }

  const onPointerMove = (e) => {
    const d = drag.current
    const el = topRef.current
    if (!d || !el) return
    const now = performance.now()
    const dt = Math.max(1, now - d.lastT)
    d.vx = 0.7 * ((e.clientX - d.lastX) / dt) + 0.3 * d.vx
    d.lastX = e.clientX
    d.lastT = now
    d.dx = e.clientX - d.sx
    d.dy = e.clientY - d.sy

    // same tilt curve as the app, flipped when grabbed low
    const a = Math.abs(d.dx) / width()
    const tilt = Math.sign(d.dx) * d.grab * Math.min((a * a) / (a + 0.12), 1.3) * 17
    gsap.set(el, { x: d.dx, y: d.dy * 0.85, rotation: tilt })

    const progress = d.dx / threshold()
    paint(progress)
    const armed = Math.abs(progress) >= 1
    if (armed !== d.armed) {
      d.armed = armed
      if (armed) vibrate(10)
    }
  }

  const onPointerUp = () => {
    const d = drag.current
    const el = topRef.current
    drag.current = null
    if (!d || !el) return
    const flick = Math.abs(d.vx) > 0.6 && Math.sign(d.vx) === Math.sign(d.dx) && Math.abs(d.dx) > 24
    const flickedBack = Math.abs(d.vx) > 0.6 && Math.sign(d.vx) !== Math.sign(d.dx)
    if (!flickedBack && (Math.abs(d.dx) >= threshold() || flick)) {
      fly(Math.sign(d.dx), { vx: d.vx })
      return
    }
    // not far enough, spring back
    paint(0)
    gsap.to(el, {
      x: 0,
      y: 0,
      rotation: 0,
      scale: 1,
      '--pk': 0,
      '--pd': 0,
      duration: prefersReducedMotion() ? 0 : 0.55,
      ease: 'elastic.out(1, 0.8)',
      onComplete: () => {
        gsap.set(el, { clearProps: 'transform' })
        el.classList.remove('is-active')
      },
    })
  }

  const onKeyDown = (e) => {
    const map = { ArrowRight: () => fly(1, { fromButton: true }), ArrowLeft: () => fly(-1, { fromButton: true }), ArrowDown: undo, Backspace: undo }
    const action = map[e.key]
    if (!action || (done && e.key !== 'ArrowDown' && e.key !== 'Backspace')) return
    e.preventDefault()
    action()
  }

  const restart = () => {
    setHistory([])
    setIndex(0)
  }

  return (
    <section className="section demo" id="demo" ref={root}>
      <div className="container demo__inner">
        <div className="demo__head">
          <p className="eyebrow js-reveal" data-index="02">
            Try it
          </p>
          <h2 className="section-title js-reveal">Go on, swipe one.</h2>
          <p className="lede js-reveal demo__lede">
            This is the real interaction, rebuilt for the browser. Drag a print right to keep it
            or left to delete it, fling it, or let it go halfway and watch it spring back. The
            arrow keys work too once the deck has focus.
          </p>
          <p className="demo__note js-reveal">These photos are made up. Nothing on this page touches yours.</p>
        </div>

        <div className="demo__play">
          <div
            className="demo__stage js-reveal"
            ref={stage}
            tabIndex={0}
            role="group"
            aria-label="Swipe demo. Right arrow keeps, left arrow deletes, down arrow undoes."
            onKeyDown={onKeyDown}
          >
            <div className="demo__deck">
              {done ? (
                <div className="demo__done">
                  <span className="demo__done-mark" aria-hidden="true">
                    ✓
                  </span>
                  <p className="demo__done-title">All caught up</p>
                  <p className="demo__done-text">
                    {queue.length
                      ? `${queue.length} selected · ${formatMB(queuedMB)} ready to free up`
                      : 'You kept everything.'}
                  </p>
                  <button type="button" className="btn btn--primary" onClick={restart}>
                    Shuffle the pile
                  </button>
                </div>
              ) : (
                [...visible].reverse().map((item) => {
                  const depth = PHOTOS.indexOf(item) - index
                  const isTop = depth === 0
                  return (
                    <div
                      key={item.id}
                      ref={isTop ? topRef : undefined}
                      className={`demo__card ${isTop ? 'demo__card--top' : ''}`}
                      style={{ '--d': depth, '--r': `${REST[depth]}deg` }}
                      onPointerDown={isTop ? onPointerDown : undefined}
                      onPointerMove={isTop ? onPointerMove : undefined}
                      onPointerUp={isTop ? onPointerUp : undefined}
                      onPointerCancel={isTop ? onPointerUp : undefined}
                    >
                      <Print item={item}>{isTop && <Stamps />}</Print>
                    </div>
                  )
                })
              )}
            </div>

            <div className="demo__buttons">
              <button
                type="button"
                className="demo__btn demo__btn--delete"
                onClick={() => fly(-1, { fromButton: true })}
                disabled={done}
                aria-label="Delete"
              >
                ✕
              </button>
              <button
                type="button"
                className="demo__btn demo__btn--undo"
                onClick={undo}
                disabled={!history.length}
                aria-label="Undo"
              >
                ↶
              </button>
              <button
                type="button"
                className="demo__btn demo__btn--keep"
                onClick={() => fly(1, { fromButton: true })}
                disabled={done}
                aria-label="Keep"
              >
                ♥
              </button>
            </div>
          </div>

          <aside className="demo__panel js-reveal" aria-live="polite">
            <p className="demo__panel-title">This session</p>
            <div className="demo__stats">
              <div>
                <strong>{Math.min(index, PHOTOS.length)}</strong>
                <span>of {PHOTOS.length} reviewed</span>
              </div>
              <div>
                <strong className="demo__kept">{kept}</strong>
                <span>kept</span>
              </div>
            </div>

            <div className="demo__queue">
              <p className="demo__queue-head">
                <span>Delete queue</span>
                <b>{queue.length ? formatMB(queuedMB) : '-'}</b>
              </p>
              {queue.length ? (
                <ul className="demo__thumbs">
                  {queue.map((p) => (
                    <li key={p.id}>
                      <Scene name={p.scene} id={`q-${p.id}`} />
                    </li>
                  ))}
                </ul>
              ) : (
                <p className="demo__empty">Swipe left on something to add it here.</p>
              )}
            </div>

            <p className="demo__fine">
              In the app, this is where you review the selection. Android then asks you to confirm,
              and everything stays restorable for 30 days.
            </p>
          </aside>
        </div>
      </div>
    </section>
  )
}
