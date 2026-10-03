// fake gallery for the hero + demo
export const PHOTOS = [
  { id: 'p1', scene: 'sunset', date: '12 Mar 2024', album: 'Camera', size: 4.2 },
  { id: 'p2', scene: 'ocean', date: 'Yesterday', album: 'WhatsApp Images', size: 0.8 },
  { id: 'p3', scene: 'forest', date: '3 Jan', album: 'Camera', size: 18.4, video: '0:42' },
  { id: 'p4', scene: 'night', date: '28 Dec 2023', album: 'Screenshots', size: 1.1 },
  { id: 'p5', scene: 'peach', date: '14 Feb', album: 'Camera', size: 5.6 },
  { id: 'p6', scene: 'lilac', date: '2 Sep 2023', album: 'Downloads', size: 2.3 },
  { id: 'p7', scene: 'mint', date: 'Today', album: 'Camera', size: 62.9, video: '2:10' },
  { id: 'p8', scene: 'dusk', date: '9 Aug 2022', album: 'WhatsApp Images', size: 0.6 },
]

export const formatMB = (mb) => (mb >= 1000 ? `${(mb / 1000).toFixed(1)} GB` : `${mb.toFixed(1)} MB`)
