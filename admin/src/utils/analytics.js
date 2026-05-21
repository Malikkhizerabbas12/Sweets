import posthog from 'posthog-js'

const key = import.meta.env.VITE_POSTHOG_KEY
const host = import.meta.env.VITE_POSTHOG_HOST || 'https://app.posthog.com'

let initialized = false

export function initAnalytics() {
  if (initialized) return
  if (!key) return
  try {
    if (localStorage.getItem('cookie_consent') !== 'true') return
  } catch (e) {
    return
  }
  posthog.init(key, {
    api_host: host,
    capture_pageview: true,
  })
  initialized = true
}

export default posthog
