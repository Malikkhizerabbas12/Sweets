import React, { useEffect, useState } from 'react'
import { Container, Paper, Typography, Table, TableHead, TableRow, TableCell, TableBody } from '@mui/material'
import api from '../utils/api'

export default function Customers() {
  const [customers, setCustomers] = useState([])
  useEffect(() => {
    const fetch = async () => {
      try {
        const { data } = await api.get('/admin/customers')
        setCustomers(data.customers || [])
      } catch (e) { console.error(e) }
    }
    fetch()
  }, [])

  return (
    <Container sx={{ p: 4 }}>
      <Paper sx={{ p: 2 }}>
        <Typography variant="h6" sx={{ mb: 2 }}>Customers</Typography>
        <Table>
          <TableHead>
            <TableRow><TableCell>ID</TableCell><TableCell>Name</TableCell><TableCell>Phone</TableCell><TableCell>Orders</TableCell></TableRow>
          </TableHead>
          <TableBody>
            {customers.map(c => (
              <TableRow key={c.id}><TableCell>{c.id}</TableCell><TableCell>{c.full_name}</TableCell><TableCell>{c.phone}</TableCell><TableCell>{c.total_orders}</TableCell></TableRow>
            ))}
          </TableBody>
        </Table>
      </Paper>
    </Container>
  )
}
