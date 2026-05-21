import React, { useEffect, useState } from 'react'
import { Container, Paper, Typography, Table, TableHead, TableRow, TableCell, TableBody } from '@mui/material'
import api from '../utils/api'
import ImageUpload from '../components/ImageUpload'

export default function Products() {
  const [products, setProducts] = useState([])
  useEffect(() => {
    const fetch = async () => {
      try {
        const { data } = await api.get('/admin/products')
        setProducts(data.products || data.products)
      } catch (e) { console.error(e) }
    }
    fetch()
  }, [])

  return (
    <Container sx={{ p: 4 }}>
      <ImageUpload />
      <Paper sx={{ p: 2 }}>
        <Typography variant="h6" sx={{ mb: 2 }}>Products</Typography>
        <Table>
          <TableHead>
            <TableRow><TableCell>ID</TableCell><TableCell>Name</TableCell><TableCell>Price</TableCell><TableCell>Stock</TableCell></TableRow>
          </TableHead>
          <TableBody>
            {products.map(p => (
              <TableRow key={p.id}><TableCell>{p.id}</TableCell><TableCell>{p.name}</TableCell><TableCell>{p.price}</TableCell><TableCell>{p.stock}</TableCell></TableRow>
            ))}
          </TableBody>
        </Table>
      </Paper>
    </Container>
  )
}
