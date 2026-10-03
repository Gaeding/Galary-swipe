import './Print.css'

// fake photos for the hero + demo, just svg so there's nothing to download
const SCENES = {
  sunset: { sky: ['#ffc39b', '#ff7e8a'], sun: '#ffe7a8', back: '#c95a74', front: '#8f3b5f' },
  ocean: { sky: ['#a8dcf7', '#5aa6e6'], sun: '#ffffff', back: '#3f7fc8', front: '#285a9c' },
  forest: { sky: ['#d3ecc8', '#8ccb9c'], sun: '#f8f4cc', back: '#4f9b6c', front: '#2e6e4d' },
  night: { sky: ['#3d3a7c', '#1d1a4a'], sun: '#f2eeff', back: '#2d2a60', front: '#16143a', stars: true },
  peach: { sky: ['#ffe4cb', '#ffbf9c'], sun: '#fff5e3', back: '#f09b78', front: '#d47155' },
  lilac: { sky: ['#e7deff', '#b6a2ff'], sun: '#ffffff', back: '#8b70f0', front: '#5b3df5' },
  mint: { sky: ['#d9f6eb', '#9ee2cb'], sun: '#ffffff', back: '#4cc69a', front: '#1d9c6f' },
  dusk: { sky: ['#f8c8db', '#9d8cf0'], sun: '#ffeaf3', back: '#6f5bc9', front: '#3f3290' },
}

export function Scene({ name = 'sunset', id }) {
  const s = SCENES[name] ?? SCENES.sunset
  const gid = `sky-${id ?? name}`
  return (
    <svg className="scene" viewBox="0 0 300 260" preserveAspectRatio="xMidYMid slice" aria-hidden="true">
      <defs>
        <linearGradient id={gid} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor={s.sky[0]} />
          <stop offset="1" stopColor={s.sky[1]} />
        </linearGradient>
      </defs>
      <rect width="300" height="260" fill={`url(#${gid})`} />
      {s.stars &&
        [
          [40, 40],
          [92, 22],
          [150, 58],
          [212, 30],
          [260, 72],
          [120, 96],
        ].map(([x, y]) => <circle key={`${x}-${y}`} cx={x} cy={y} r="1.6" fill="#fff" opacity="0.8" />)}
      <circle cx="208" cy="86" r="30" fill={s.sun} opacity="0.92" />
      <path d="M0,190 Q90,120 190,176 L190,260 L0,260 Z" fill={s.back} />
      <path d="M70,260 Q170,140 300,168 L300,260 Z" fill={s.front} />
    </svg>
  )
}

// same layout as the swipe card in the app
export default function Print({ item, children, className = '', style }) {
  return (
    <div className={`print ${className}`} style={style}>
      <div className="print__photo">
        <Scene name={item.scene} id={item.id} />
        {item.video && (
          <span className="print__play" aria-hidden="true">
            <svg viewBox="0 0 24 24" width="22" height="22">
              <path d="M8 5.5v13l11-6.5z" fill="currentColor" />
            </svg>
          </span>
        )}
        {children}
      </div>
      <div className="print__caption">
        <div className="print__text">
          <span className="print__date">{item.date}</span>
          <span className="print__meta">
            {item.album} · {item.size} MB
          </span>
        </div>
        <span className={`print__chip ${item.video ? 'print__chip--video' : ''}`}>
          {item.video ? `▶ ${item.video}` : 'Photo'}
        </span>
      </div>
    </div>
  )
}

// opacity/scale come from --pk / --pd (see Print.css)
export function Stamps() {
  return (
    <>
      <span className="stamp stamp--keep" aria-hidden="true">
        Keep
      </span>
      <span className="stamp stamp--delete" aria-hidden="true">
        Delete
      </span>
    </>
  )
}
