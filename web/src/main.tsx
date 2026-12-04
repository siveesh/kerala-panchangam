import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.tsx'
import { registerSW } from 'virtual:pwa-register'

// autoUpdate: when a new service worker takes control the page reloads itself, so a
// stale cached build never lingers. Also re-check hourly and whenever the app is reopened.
registerSW({
  immediate: true,
  onRegistered(registration) {
    if (!registration) return
    setInterval(() => { void registration.update() }, 60 * 60 * 1000)
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'visible') void registration.update()
    })
  },
})

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <App />
  </StrictMode>,
)
