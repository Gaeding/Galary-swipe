import Navbar from './components/Navbar'
import Hero from './components/Hero'
import Intro from './components/Intro'
import Features from './components/Features'
import Demo from './components/Demo'
import Safety from './components/Safety'
import Download from './components/Download'
import Faq from './components/Faq'
import Footer from './components/Footer'

export default function App() {
  return (
    <>
      <Navbar />
      <main>
        <Hero />
        <Intro />
        <Features />
        <Demo />
        <Safety />
        <Download />
        <Faq />
      </main>
      <Footer />
    </>
  )
}
