import React, { useEffect, useState } from 'react'
import { Button, Box, Typography } from '@mui/material'
import { initAnalytics } from '../utils/analytics'

export default function CookieConsent() {
  const [consent, setConsent] = useState(() => {
    try {
      return localStorage.getItem('cookie_consent') === 'true'
    } catch (e) {
      return false
    }
  })

  useEffect(() => {
    if (consent) initAnalytics()
  }, [consent])

  function accept() {
    try { localStorage.setItem('cookie_consent', 'true') } catch (e) {}
    setConsent(true)
  }

  function decline() {
    try { localStorage.setItem('cookie_consent', 'false') } catch (e) {}
    setConsent(false)
  }

  if (consent) return null

  return (
    <Box sx={{position: 'fixed', left: 16, right: 16, bottom: 16, bgcolor: 'background.paper', p:2, boxShadow: 3, borderRadius: 1, display: 'flex', alignItems:'center', gap:2, zIndex: 2000}}>
      <Box sx={{flex: 1}}>
        <Typography variant="body1">We use cookies for analytics and a better experience. Do you accept?</Typography>
      </Box>
      <Box>
        <Button onClick={decline} sx={{mr:1}}>Decline</Button>
        <Button variant="contained" onClick={accept}>Accept</Button>
      </Box>
    </Box>
  )
}
