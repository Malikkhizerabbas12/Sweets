import React, { useEffect, useState } from 'react'
import {
  Chip,
  Container,
  Paper,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableRow,
  Typography,
} from '@mui/material'
import api from '../utils/api'

export default function Messages() {
  const [messages, setMessages] = useState([])

  useEffect(() => {
    const fetch = async () => {
      try {
        const { data } = await api.get('/admin/messages')
        setMessages(data.messages || [])
      } catch (e) {
        console.error(e)
      }
    }
    fetch()
  }, [])

  return (
    <Container sx={{ p: 4 }}>
      <Paper sx={{ p: 2 }}>
        <Typography variant="h6" sx={{ mb: 2 }}>Messages</Typography>
        <Table>
          <TableHead>
            <TableRow>
              <TableCell>Name</TableCell>
              <TableCell>Contact</TableCell>
              <TableCell>Message</TableCell>
              <TableCell>Status</TableCell>
              <TableCell>Date</TableCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {messages.map((message) => (
              <TableRow key={message.id}>
                <TableCell>{message.name}</TableCell>
                <TableCell>
                  <Typography variant="body2">{message.phone || '-'}</Typography>
                  <Typography variant="caption" color="text.secondary">
                    {message.email || '-'}
                  </Typography>
                </TableCell>
                <TableCell sx={{ maxWidth: 420 }}>{message.message}</TableCell>
                <TableCell>
                  <Chip
                    size="small"
                    color={message.is_read ? 'default' : 'success'}
                    label={message.is_read ? 'Read' : 'New'}
                  />
                </TableCell>
                <TableCell>{message.created_at}</TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </Paper>
    </Container>
  )
}
