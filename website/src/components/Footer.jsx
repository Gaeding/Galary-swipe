import BrandMark from './BrandMark'
import Byline from './Byline'
import './Footer.css'

export default function Footer() {
  return (
    <footer className="site-footer">
      <div className="container">
        <div className="site-footer__top">
          <a className="site-footer__brand" href="#top">
            <BrandMark size={36} />
            <span className="site-footer__name">
              <span className="site-footer__name-accent">Gal</span>Swipe
            </span>
          </a>

          <p className="site-footer__note">
            © GalSwipe 2026. Swipe through your gallery, keep what matters, delete what
            doesn&rsquo;t.
          </p>
        </div>

        <Byline />
      </div>
    </footer>
  )
}
