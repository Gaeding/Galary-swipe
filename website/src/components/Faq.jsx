import { useLayoutEffect, useRef } from 'react'
import gsap from 'gsap'
import { revealOnScroll } from '../lib/reveal'
import { FAQ } from '../faq'
import './Faq.css'

// <details> so the answers are in the html (for search engines) even when collapsed
export default function Faq() {
  const root = useRef(null)

  useLayoutEffect(() => {
    const ctx = gsap.context(() => {
      revealOnScroll('.faq__head > *', { trigger: root.current, stagger: 0.08 })
      revealOnScroll('.faq__item', { trigger: '.faq__list', stagger: 0.05, y: 14 })
    }, root)
    return () => ctx.revert()
  }, [])

  return (
    <section className="section faq" id="faq" ref={root} aria-labelledby="faq-title">
      <div className="container faq__inner">
        <div className="faq__head">
          <p className="eyebrow js-reveal" data-index="05">
            FAQ
          </p>
          <h2 className="section-title js-reveal" id="faq-title">
            Questions, answered.
          </h2>
          <p className="lede js-reveal">
            The things people usually ask before trusting an app with their photos.
          </p>
        </div>

        <div className="faq__list">
          {FAQ.map(({ q, a }) => (
            <details className="faq__item js-reveal" key={q}>
              <summary>
                <h3>{q}</h3>
                <span className="faq__icon" aria-hidden="true" />
              </summary>
              <p>{a}</p>
            </details>
          ))}
        </div>
      </div>
    </section>
  )
}
