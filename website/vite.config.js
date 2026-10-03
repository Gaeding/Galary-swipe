import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'
import { FAQ } from './src/faq.js'

// FAQPage json-ld from src/faq.js (dev + build)
function faqStructuredData() {
  const faqPage = {
    '@context': 'https://schema.org',
    '@type': 'FAQPage',
    '@id': 'https://galswipe.jasgun.me/#faq',
    mainEntity: FAQ.map(({ q, a }) => ({
      '@type': 'Question',
      name: q,
      acceptedAnswer: { '@type': 'Answer', text: a },
    })),
  }

  return {
    name: 'galswipe-faq-structured-data',
    transformIndexHtml() {
      return [
        {
          tag: 'script',
          attrs: { type: 'application/ld+json' },
          children: JSON.stringify(faqPage, null, 2),
          injectTo: 'head',
        },
      ]
    },
  }
}

// https://vite.dev/config/
export default defineConfig({
  plugins: [react(), faqStructuredData()],
})
