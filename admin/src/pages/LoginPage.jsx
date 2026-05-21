import React, { useState } from 'react'
import { Container, Box, TextField, Button, Typography, Alert } from '@mui/material'
import api from '../utils/api'

export default function LoginPage() {
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')

  const handleSubmit = async () => {
    setError('')
    try {
      const { data } = await api.post('/admin/login', { username, password })
      if (data.success && data.token) {
        localStorage.setItem('es_admin_token', data.token)
        window.location.href = '/dashboard'
      } else {
        setError(data.message || 'Login failed')
      }
    } catch (e) {
      setError(e.response?.data?.message || e.message)
    }
  }

  return (
    <Container maxWidth="sm">
      <Box sx={{ mt: 8 }}>
        <Typography variant="h5" gutterBottom>Admin Login</Typography>
        {error && <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>}
        <TextField fullWidth label="Username" value={username} onChange={(e) => setUsername(e.target.value)} sx={{ mb: 2 }} />
        <TextField fullWidth type="password" label="Password" value={password} onChange={(e) => setPassword(e.target.value)} sx={{ mb: 2 }} />
        <Button variant="contained" onClick={handleSubmit}>Login</Button>
      </Box>
    </Container>
  )
}
