import React from 'react'
import { AppBar, Toolbar, Typography, IconButton } from '@mui/material'
import LogoutIcon from '@mui/icons-material/Logout'

export default function Topbar() {
  const handleLogout = () => {
    localStorage.removeItem('es_admin_token')
    window.location.href = '/login'
  }
  return (
    <AppBar position="static" color="transparent" elevation={0} sx={{ borderBottom: '1px solid #eee' }}>
      <Toolbar>
        <Typography variant="h6" sx={{ flex: 1 }}>EarthSweets Admin</Typography>
        <IconButton onClick={handleLogout}><LogoutIcon /></IconButton>
      </Toolbar>
    </AppBar>
  )
}
