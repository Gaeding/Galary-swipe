import { useLayoutEffect, useRef } from 'react'
import gsap from 'gsap'
import { revealOnScroll } from '../lib/reveal'
import './Features.css'

const FEATURES = [
  {
    id: '01',
    tone: 'violet',
    title: 'Cards that feel like real prints',
    body: (
      <>
        Every photo is a framed print on a slightly messy pile. It follows your finger 1:1,
        tilts the way a card held at one corner would, keeps the speed of your flick, and the
        next one rises into place underneath.
      </>
    ),
    gestures: [
      ['→', 'Keep', 'keep'],
      ['←', 'Delete', 'delete'],
      ['↓', 'Undo', 'undo'],
      ['Tap', 'Full screen', 'undo'],
    ],
  },
  {
    id: '02',
    tone: 'green',
    title: 'Haptics at the moments that matter',
    body: (
      <>
        A soft tick as you near the decision point, a firm click when letting go will act, a
        lighter double beat for keep than for delete. Tuned to your phone&rsquo;s vibration
        motor, and silent if you&rsquo;ve turned touch feedback off.
      </>
    ),
  },
  {
    id: '03',
    tone: 'orange',
    title: 'Nothing is deleted on a swipe',
    body: (
      <>
        Swiping left only adds to a delete queue. Review it, tap anything to keep it after all,
        then confirm. Android shows its own dialog before a single file moves.
      </>
    ),
  },
  {
    id: '04',
    tone: 'blue',
    title: 'Thirty days to change your mind',
    body: (
      <>
        Deleted items go to Android&rsquo;s system trash, not into oblivion. The built-in{' '}
        <code>Recently deleted</code> screen shows what&rsquo;s there, how long is left, and
        restores anything with a tap.
      </>
    ),
  },
  {
    id: '05',
    tone: 'violet',
    title: 'Clean by album or by kind',
    body: (
      <>
        Camera, WhatsApp Images, Screenshots, Downloads: every gallery folder gets its own card
        with a cover photo. Or narrow it down to photos, videos, screenshots, or large files
        biggest-first.
      </>
    ),
  },
  {
    id: '06',
    tone: 'green',
    title: 'Stop whenever you like',
    body: (
      <>
        Progress and your selection are saved on every swipe. Pause, close the app, restart the
        phone. The home screen offers to pick up exactly where you left off.
      </>
    ),
  },
  {
    id: '07',
    tone: 'orange',
    title: 'Built for galleries of tens of thousands',
    body: (
      <>
        The library is indexed as compact typed arrays, metadata loads in small pages ahead of
        you, thumbnails are decoded natively at display size, and there&rsquo;s only ever one
        video player alive.
      </>
    ),
  },
]

export default function Features() {
  const root = useRef(null)

  useLayoutEffect(() => {
    const ctx = gsap.context(() => {
      revealOnScroll('.features__head > *', { trigger: root.current, stagger: 0.08 })
      revealOnScroll('.feature', { trigger: '.features__list', stagger: 0.06, y: 18 })
    }, root)
    return () => ctx.revert()
  }, [])

  return (
    <section className="section features" id="features" ref={root}>
      <div className="container">
        <div className="features__head">
          <p className="eyebrow js-reveal" data-index="01">
            Features
          </p>
          <h2 className="section-title js-reveal">Fast to swipe. Hard to regret.</h2>
        </div>

        <div className="features__list">
          {FEATURES.map((f) => (
            <article className="feature js-reveal" key={f.id} data-tone={f.tone}>
              <span className="feature__id" aria-hidden="true">
                {f.id}
              </span>
              <h3 className="feature__title">{f.title}</h3>
              <div className="feature__body">
                <p>{f.body}</p>

                {f.gestures && (
                  <ul className="feature__gestures">
                    {f.gestures.map(([key, label, kind]) => (
                      <li key={label} data-kind={kind}>
                        <kbd>{key}</kbd>
                        <span>{label}</span>
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            </article>
          ))}
        </div>
      </div>
    </section>
  )
}
