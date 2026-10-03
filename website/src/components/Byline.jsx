import { author } from '../config'
import './Byline.css'

// same byline as the Switchboard / QRCraft sites
export default function Byline() {
  return (
    <div className="byline">
      <span>
        Made by <strong>{author.name}</strong>
      </span>

      <nav aria-label="Links to the author">
        <a href={author.portfolio} target="_blank" rel="me noopener noreferrer">
          Portfolio
        </a>
        <a href={author.github} target="_blank" rel="me noopener noreferrer">
          GitHub
        </a>
        <a href={author.chai} target="_blank" rel="me noopener noreferrer">
          BuyMeChai
        </a>
      </nav>
    </div>
  )
}
