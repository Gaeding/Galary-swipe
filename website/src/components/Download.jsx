import { useLayoutEffect, useRef } from 'react'
import gsap from 'gsap'
import BrandMark from './BrandMark'
import { revealOnScroll } from '../lib/reveal'
import { build, links } from '../config'
import './Download.css'

export default function Download() {
  const root = useRef(null)

  useLayoutEffect(() => {
    const ctx = gsap.context(() => {
      revealOnScroll('.download__head > *, .target, .download__heads-up, .download__source', {
        trigger: root.current,
        stagger: 0.07,
      })
    }, root)
    return () => ctx.revert()
  }, [])

  return (
    <section className="section download" id="download" ref={root}>
      <div className="container download__inner">
        <div className="download__head">
          <p className="eyebrow js-reveal" data-index="04">
            Get it
          </p>
          <h2 className="section-title js-reveal">One APK. Your gallery, tidied.</h2>
          <p className="lede js-reveal download__lede">
            Download the app, allow access to photos and videos when it asks, and start swiping.
            No account, no sign-up, no ads.
          </p>
        </div>

        <div className="download__col">
          <a className="target js-reveal" href={links.download}>
            <BrandMark size={52} />
            <span className="target__text">
              <span className="target__label">GalSwipe for Android</span>
              <span className="target__meta">
                v{build.version} · {build.size} · {build.req}
              </span>
            </span>
            <span className="target__arrow" aria-hidden="true">
              ↓
            </span>
          </a>

          {/* most people get the play protect prompt when sideloading, better to say it upfront */}
          <div className="download__heads-up js-reveal">
            <p className="download__heads-up-title">Installing from outside the Play Store</p>
            <p>
              Your phone may ask to allow installs from your browser, and Google Play Protect may
              offer to <em>Scan app</em> because it hasn&rsquo;t seen GalSwipe before. Let it
              scan, or tap <em>More details → Install anyway</em>. The app is signed, targets
              the latest Android, and only asks for access to photos and videos.
            </p>
          </div>

          <p className="download__source js-reveal">
            Want to see how it&rsquo;s built? Flutter UI, Kotlin MediaStore bridge, custom swipe
            physics. <a href={links.source}>View the source →</a>
          </p>
        </div>
      </div>
    </section>
  )
}
