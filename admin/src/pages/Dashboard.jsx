import React, { useEffect, useState } from 'react'
import { Container, Grid, Paper, Typography } from '@mui/material'
import { LineChart, Line, XAxis, YAxis, Tooltip, ResponsiveContainer } from 'recharts'
import api from '../utils/api'

export default function Dashboard() {
  const [data, setData] = useState(null)
  useEffect(() => {
    const fetch = async () => {
      try {
        const { data } = await api.get('/admin/dashboard')
        setData(data)
      } catch (e) {
        console.error(e)
      }
    }
    fetch()
  }, [])

  if (!data) return <Container sx={{ p: 4 }}>Loading...</Container>

  const chartData = data.sales.labels.map((label, i) => ({ name: label, value: data.sales.values[i] }))

  return (
    <Container sx={{ p: 4 }}>
      <Grid container spacing={2}>
        <Grid item xs={12} md={8}>
          <Paper sx={{ p: 2 }}>
            <Typography variant="h6">Sales (last 7 days)</Typography>
            <ResponsiveContainer width="100%" height={200}>
              <LineChart data={chartData}><XAxis dataKey="name" /><YAxis /><Tooltip /><Line type="monotone" dataKey="value" stroke="#1976d2" /></LineChart>
            </ResponsiveContainer>
          </Paper>
        </Grid>
        <Grid item xs={12} md={4}>
          <Paper sx={{ p: 2 }}>
            <Typography variant="h6">Mini Stats</Typography>
            {data.mini_stats.map(s => (
              <Typography key={s.label}>{s.label}: {s.value}</Typography>
            ))}
          </Paper>
        </Grid>

        <Grid item xs={12}>
          <Paper sx={{ p: 2 }}>
            <Typography variant="h6">Recent Orders</Typography>
            {data.recent_orders.map(o => (
              <Typography key={o.id}>{o.id} — {o.customer} — {o.amount}</Typography>
            ))}
          </Paper>
        </Grid>

        <Grid item xs={12}>
          <Paper sx={{ p: 2 }}>
            <Typography variant="h6">Recent Messages</Typography>
            {(data.recent_messages || []).map(m => (
              <Typography key={m.id}>{m.name} - {m.phone || m.email || 'No contact'} - {m.message}</Typography>
            ))}
          </Paper>
        </Grid>
      </Grid>
    </Container>
  )
}
