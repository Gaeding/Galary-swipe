const REPO = 'https://github.com/Jasgun9/GalSwipe'

// releases/latest/download always points at the newest release,
// the asset just has to be called GalSwipe.apk
export const links = {
  source: REPO,
  download: `${REPO}/releases/latest/download/GalSwipe.apk`,
  releases: `${REPO}/releases`,
}

export const author = {
  name: 'Jasgun Singh',
  portfolio: 'https://jasgun.me',
  github: 'https://github.com/Jasgun9',
  chai: 'https://buymeachai.ezee.li/Jasgunsingh',
}

// from the signed release apk
export const build = {
  file: 'GalSwipe.apk',
  size: '45.5 MB',
  req: 'Android 8.0+',
  version: '1.0.0',
}
