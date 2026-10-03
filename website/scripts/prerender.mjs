// Runs after both vite builds (see package.json). Renders the app to html and
// puts it in dist/index.html. The FAQ json-ld comes from vite.config.js.
import { readFile, rm, writeFile } from 'node:fs/promises'
import { fileURLToPath, pathToFileURL } from 'node:url'
import path from 'node:path'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const htmlPath = path.join(root, 'dist', 'index.html')
const ssrDir = path.join(root, 'dist-ssr')

const { render } = await import(pathToFileURL(path.join(ssrDir, 'entry-server.js')).href)
const appHtml = render()

let html = await readFile(htmlPath, 'utf8')
if (!html.includes('<div id="root"></div>')) {
  throw new Error('prerender: could not find the empty #root in dist/index.html')
}
html = html.replace('<div id="root"></div>', `<div id="root">${appHtml}</div>`)

await writeFile(htmlPath, html)
await rm(ssrDir, { recursive: true, force: true })

const words = appHtml.replace(/<[^>]+>/g, ' ').split(/\s+/).filter(Boolean).length
console.log(`prerender: wrote ${words} words of content into dist/index.html`)
