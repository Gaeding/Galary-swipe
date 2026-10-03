import { useEffect, useState } from 'react'
import BrandMark from './BrandMark'
import { links } from '../config'
import './Navbar.css'

export default function Navbar() {
  const [scrolled, setScrolled] = useState(false)

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 12)
    onScroll()
    window.addEventListener('scroll', onScroll, { passive: true })
    return () => window.removeEventListener('scroll', onScroll)
  }, [])

  return (
    <header className={`nav ${scrolled ? 'nav--scrolled' : ''}`}>
      <div className="container nav__inner">
        <a className="nav__brand" href="#top">
          <BrandMark size={26} />
          GalSwipe
        </a>

        <nav className="nav__links" aria-label="Sections">
          <a href="#features">Features</a>
          <a href="#demo">Try it</a>
          <a href="#safety">How it works</a>
          <a href="#faq">FAQ</a>
          <a href={links.source}>Source</a>
        </nav>

        <a className="btn btn--primary nav__cta" href="#download">
          Download
        </a>
      </div>
    </header>
  )
}
