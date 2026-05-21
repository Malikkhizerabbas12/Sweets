import React, { useEffect, useState } from 'react'
import { Container, Paper, Typography, Table, TableHead, TableRow, TableCell, TableBody } from '@mui/material'
import api from '../utils/api'

export default function Orders() {
  const [orders, setOrders] = useState([])
  useEffect(() => {
    const fetch = async () => {
      try {
        const { data } = await api.get('/admin/orders')
        setOrders(data.orders || [])
      } catch (e) { console.error(e) }
    }
    fetch()
  }, [])

  return (
    <Container sx={{ p: 4 }}>
      <Paper sx={{ p: 2 }}>
        <Typography variant="h6" sx={{ mb: 2 }}>Orders</Typography>
        <Table>
          <TableHead>
            <TableRow><TableCell>Order</TableCell><TableCell>Customer</TableCell><TableCell>Amount</TableCell><TableCell>Status</TableCell></TableRow>
          </TableHead>
          <TableBody>
            {orders.map(o => (
              <TableRow key={o.id}><TableCell>{o.order_number}</TableCell><TableCell>{o.customer_name}</TableCell><TableCell>{o.total_amount}</TableCell><TableCell>{o.status}</TableCell></TableRow>
            ))}
          </TableBody>
        </Table>
      </Paper>
    </Container>
  )
}
