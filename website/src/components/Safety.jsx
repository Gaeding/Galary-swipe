import { useLayoutEffect, useRef } from 'react'
import gsap from 'gsap'
import { revealOnScroll, prefersReducedMotion } from '../lib/reveal'
import './Safety.css'

const STEPS = [
  {
    n: '1',
    tone: 'delete',
    title: 'Swipe',
    body: "Left adds the item to a delete queue. The file itself isn't touched.",
  },
  {
    n: '2',
    tone: 'orange',
    title: 'Review',
    body: 'See everything you selected, with the total size. Tap anything to keep it after all.',
  },
  {
    n: '3',
    tone: 'violet',
    title: 'Confirm',
    body: "Tap Move to Trash, then Android's own dialog asks you to allow it. Two clear yeses.",
  },
  {
    n: '4',
    tone: 'keep',
    title: 'Restore, if needed',
    body: "Items wait in Android's trash for 30 days. Recently deleted brings any of them back.",
  },
]

export default function Safety() {
  const root = useRef(null)

  useLayoutEffect(() => {
    const ctx = gsap.context(() => {
      revealOnScroll('.safety__head > *', { trigger: root.current, stagger: 0.08 })
      revealOnScroll('.step', { trigger: '.safety__steps', stagger: 0.12, y: 24 })
      if (!prefersReducedMotion()) {
        gsap.fromTo(
          '.safety__line-fill',
          { scaleX: 0 },
          {
            scaleX: 1,
            ease: 'none',
            scrollTrigger: { trigger: '.safety__steps', start: 'top 80%', end: 'bottom 55%', scrub: 0.6 },
          },
        )
      }
    }, root)
    return () => ctx.revert()
  }, [])

  return (
    <section className="section safety" id="safety" ref={root}>
      <div className="container">
        <div className="safety__head">
          <p className="eyebrow js-reveal" data-index="03">
            How deleting works
          </p>
          <h2 className="section-title js-reveal">Fast to clear. Impossible to fumble.</h2>
          <p className="lede js-reveal">
            A gallery cleaner should never surprise you. Every photo goes through four steps before
            it&rsquo;s really gone, and the last one gives you a month to change your mind.
          </p>
        </div>

        <div className="safety__track">
          <span className="safety__line" aria-hidden="true">
            <span className="safety__line-fill" />
          </span>
          <ol className="safety__steps">
            {STEPS.map((s) => (
              <li className="step js-reveal" key={s.n} data-tone={s.tone}>
                <span className="step__n">{s.n}</span>
                <h3 className="step__title">{s.title}</h3>
                <p className="step__body">{s.body}</p>
              </li>
            ))}
          </ol>
        </div>

        <p className="safety__privacy js-reveal">
          <span className="safety__lock" aria-hidden="true">
            <svg viewBox="0 0 24 24" width="16" height="16">
              <path
                d="M7 10V8a5 5 0 0 1 10 0v2h1a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1v-9a1 1 0 0 1 1-1h1Zm2 0h6V8a3 3 0 0 0-6 0v2Z"
                fill="currentColor"
              />
            </svg>
          </span>
          GalSwipe has no internet permission. Your photos physically can&rsquo;t leave your phone.
        </p>
      </div>
    </section>
  )
}
