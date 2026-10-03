// launcher icon (ic_launcher_foreground.xml), viewBox cropped to the 72x72 safe zone
const CARD = 'M43,33 H65 A5,5 0 0 1 70,38 V70 A5,5 0 0 1 65,75 H43 A5,5 0 0 1 38,70 V38 A5,5 0 0 1 43,33 Z'

export default function BrandMark({ size = 20 }) {
  return (
    <svg
      className="brand-mark"
      width={size}
      height={size}
      viewBox="18 18 72 72"
      aria-hidden="true"
      focusable="false"
    >
      <rect x="18" y="18" width="72" height="72" rx="17" fill="#5B3DF5" />
      <path d={CARD} fill="#FF8A7A" transform="translate(-6 1) rotate(-13 54 54)" />
      <path d={CARD} fill="#FFFFFF" transform="translate(5 -1) rotate(7 54 54)" />
    </svg>
  )
}
