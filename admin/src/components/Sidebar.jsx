import React from 'react'
import { Drawer, List, ListItemButton, ListItemIcon, ListItemText, Box } from '@mui/material'
import DashboardIcon from '@mui/icons-material/Dashboard'
import InventoryIcon from '@mui/icons-material/Inventory'
import ShoppingBagIcon from '@mui/icons-material/ShoppingBag'
import PeopleIcon from '@mui/icons-material/People'
import MessageIcon from '@mui/icons-material/Message'
import { useNavigate } from 'react-router-dom'

export default function Sidebar() {
  const navigate = useNavigate()
  const items = [
    { label: 'Dashboard', icon: <DashboardIcon />, path: '/dashboard' },
    { label: 'Products', icon: <InventoryIcon />, path: '/products' },
    { label: 'Orders', icon: <ShoppingBagIcon />, path: '/orders' },
    { label: 'Customers', icon: <PeopleIcon />, path: '/customers' },
    { label: 'Messages', icon: <MessageIcon />, path: '/messages' },
  ]
  return (
    <Drawer variant="permanent" anchor="left">
      <Box sx={{ width: 240 }}>
        <List>
          {items.map(i => (
            <ListItemButton key={i.label} onClick={() => navigate(i.path)}>
              <ListItemIcon>{i.icon}</ListItemIcon>
              <ListItemText primary={i.label} />
            </ListItemButton>
          ))}
        </List>
      </Box>
    </Drawer>
  )
}
