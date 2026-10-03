import { useLayoutEffect, useRef } from 'react'
import gsap from 'gsap'
import Print, { Stamps } from './Print'
import { PHOTOS } from '../data'
import { prefersReducedMotion } from '../lib/reveal'
import './Hero.css'

const PILE = PHOTOS.slice(0, 5)

// depth 0 = top card
const REST = [0, -3.2, 3.6, -1.5, 2]
const pose = (depth) => ({
  x: 0,
  y: Math.min(depth, 2) * 16,
  scale: 1 - Math.min(depth, 2) * 0.05,
  rotation: REST[depth] ?? 0,
  opacity: depth > 2 ? 0 : 1,
  '--pk': 0,
  '--pd': 0,
})

export default function Hero() {
  const root = useRef(null)

  useLayoutEffect(() => {
    const ctx = gsap.context(() => {
      const cards = gsap.utils.toArray('.pile__card')
      cards.forEach((card, i) => gsap.set(card, pose(i)))

      if (prefersReducedMotion()) {
        gsap.set('.js-reveal, .hero__stage', { opacity: 1, y: 0 })
        return
      }

      gsap
        .timeline({ defaults: { ease: 'power3.out' } })
        .fromTo('.hero__copy .js-reveal', { opacity: 0, y: 18 }, { opacity: 1, y: 0, duration: 0.65, stagger: 0.075 })
        .fromTo('.hero__stage', { opacity: 0, y: 30 }, { opacity: 1, y: 0, duration: 0.9 }, 0.15)
        .fromTo('.hero__float', { opacity: 0, scale: 0.85 }, { opacity: 1, scale: 1, duration: 0.6, stagger: 0.12, ease: 'back.out(1.8)' }, 0.6)

      // loop: keep one, delete the next, ...
      const loop = gsap.timeline({ repeat: -1, delay: 1.2 })
      for (let k = 0; k < cards.length - 1; k++) {
        const dir = k % 2 === 0 ? 1 : -1
        const top = cards[k]
        const stamp = dir > 0 ? '--pk' : '--pd'
        loop
          .to(top, { x: dir * 78, y: -6, rotation: dir * 9, [stamp]: 1, duration: 0.75, ease: 'power2.inOut' })
          .to(top, { x: dir * 560, y: 80, rotation: dir * 30, opacity: 0, duration: 0.42, ease: 'power2.in' }, '+=0.18')
        cards.slice(k + 1).forEach((card, j) => {
          loop.to(card, { ...pose(j), duration: 0.55, ease: 'back.out(1.5)' }, j === 0 ? '<0.12' : '<')
        })
        loop.to({}, { duration: 0.55 })
      }
      // deal the pile back in
      loop
        .to(cards[cards.length - 1], { opacity: 0, y: -20, duration: 0.3 })
        .set(cards, { opacity: 0 })
        .add(() => cards.forEach((card, i) => gsap.set(card, { ...pose(i), opacity: 0, y: -40 })))
        .to(cards.slice(0, 3).reverse(), { opacity: 1, y: (i) => (2 - i) * 16, duration: 0.5, stagger: 0.12, ease: 'back.out(1.6)' })
        .to({}, { duration: 0.5 })

      gsap.to('.hero__float--queue', { y: -8, duration: 2.4, yoyo: true, repeat: -1, ease: 'sine.inOut' })
      gsap.to('.hero__float--undo', { y: 7, duration: 2.8, yoyo: true, repeat: -1, ease: 'sine.inOut' })
    }, root)

    return () => ctx.revert()
  }, [])

  return (
    <section className="hero" id="top" ref={root}>
      <div className="container hero__inner">
        <div className="hero__copy">
          <p className="hero__tag js-reveal">
            <span className="hero__dot" aria-hidden="true" />
            Free gallery cleaner for Android
          </p>

          <h1 className="hero__title js-reveal">
            Swipe through
            <br />
            your <span className="hero__accent">gallery.</span>
          </h1>

          <p className="hero__sub js-reveal">
            Keep what matters, clear out what doesn&rsquo;t. One photo or video at a time, as
            fast as you can flick, and nothing is deleted until you say so.
          </p>

          <div className="hero__actions js-reveal">
            <a className="btn btn--primary" href="#download">
              Download for Android
            </a>
            <a className="btn btn--ghost" href="#demo">
              Try the swipe
            </a>
          </div>

          <ul className="hero__meta js-reveal">
            <li>
              <span>Gestures</span>
              <b className="hero__k">→</b> Keep · <b className="hero__d">←</b> Delete · ↓ Undo
            </li>
            <li>
              <span>Uploads</span>Never
            </li>
            <li>
              <span>Deleted items</span>Restorable for 30 days
            </li>
          </ul>
        </div>

        <div className="hero__stage" aria-hidden="true">
          <div className="pile">
            {PILE.map((item, i) => (
              <div className="pile__card" key={item.id} style={{ zIndex: PILE.length - i }}>
                <Print item={item}>
                  <Stamps />
                </Print>
              </div>
            ))}
          </div>

          <div className="hero__float hero__float--queue">
            <svg viewBox="0 0 24 24" width="15" height="15">
              <path
                d="M9 3h6l1 2h4v2H4V5h4l1-2Zm-3 6h12l-1 12H7L6 9Z"
                fill="currentColor"
              />
            </svg>
            12 · 1.4 GB
          </div>
          <div className="hero__float hero__float--undo">↶ Pull down to undo</div>

          <div className="hero__buttons">
            <span className="hero__btn hero__btn--delete">✕</span>
            <span className="hero__btn hero__btn--undo">↶</span>
            <span className="hero__btn hero__btn--keep">♥</span>
          </div>
        </div>
      </div>
    </section>
  )
}
