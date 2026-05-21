import React from 'react'
import { Routes, Route, Navigate } from 'react-router-dom'
import LoginPage from './pages/LoginPage'
import Dashboard from './pages/Dashboard'
import Products from './pages/Products'
import Orders from './pages/Orders'
import Customers from './pages/Customers'
import Messages from './pages/Messages'
import Topbar from './components/Topbar'
import Sidebar from './components/Sidebar'
import { Box } from '@mui/material'

function App() {
  const token = localStorage.getItem('es_admin_token')
  return (
    <Box sx={{ display: 'flex', height: '100vh' }}>
      {token && <Sidebar />}
      <Box sx={{ flex: 1 }}>
        {token && <Topbar />}
        <Routes>
          <Route path="/login" element={<LoginPage />} />
          <Route path="/" element={token ? <Navigate to="/dashboard" /> : <Navigate to="/login" />} />
          <Route path="/dashboard" element={<Dashboard />} />
          <Route path="/products" element={<Products />} />
          <Route path="/orders" element={<Orders />} />
          <Route path="/customers" element={<Customers />} />
          <Route path="/messages" element={<Messages />} />
        </Routes>
      </Box>
    </Box>
  )
}

export default App
