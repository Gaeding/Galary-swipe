import { useLayoutEffect, useRef } from 'react'
import gsap from 'gsap'
import { revealOnScroll } from '../lib/reveal'
import './Intro.css'

export default function Intro() {
  const root = useRef(null)

  useLayoutEffect(() => {
    const ctx = gsap.context(() => {
      revealOnScroll('.intro__statement, .intro__note', {
        trigger: root.current,
        stagger: 0.1,
        y: 16,
      })
    }, root)
    return () => ctx.revert()
  }, [])

  return (
    <section className="section intro" ref={root}>
      <div className="container intro__inner">
        <p className="intro__statement js-reveal">
          Thousands of photos you&rsquo;ll never open again.
          <span> One swipe each, and your phone has room to breathe.</span>
        </p>

        <p className="intro__note js-reveal">
          GalSwipe is a photo and video cleaner that works directly with Android&rsquo;s own media
          library. Nothing is uploaded or copied, the app has no internet permission at all, and
          nothing leaves your gallery until you review the selection and Android itself asks you to
          confirm.
        </p>
      </div>
    </section>
  )
}
