# GalSwipe website

Landing page for the app. React + Vite, animations with GSAP. Same colours and fonts as the app.

```bash
npm install
npm run dev
npm run build     # builds + prerenders into dist/
npm run preview
npm run lint
```

## Notes

- `npm run build` prerenders the page (`src/entry-server.jsx` + `scripts/prerender.mjs`) so the html actually has the content in it. React hydrates it in the browser.
- The FAQ questions live in `src/faq.js`. The FAQPage json-ld is generated from the same file in `vite.config.js`, so only edit them there.
- The "Try it" section is a small reimplementation of the app's swipe deck (`src/components/Demo.jsx`).
- Download link points at `releases/latest/download/GalSwipe.apk` on GitHub, so the release asset needs that exact name.

Before deploying, check the repo url in `src/config.js` and the domain (`galswipe.jasgun.me`) in `index.html`, `public/robots.txt` and `public/sitemap.xml`.

## Deploying

It's just static files, so nginx serves `dist/` directly. The repo is cloned to `/var/www/galswipe` on the server and the site is built in place; the server block is in [`../deploy/nginx/galswipe.jasgun.me.conf`](../deploy/nginx/galswipe.jasgun.me.conf) along with the setup commands.

To ship a change: `git pull`, then `npm ci && npm run build` in `website/`. No nginx reload needed.
