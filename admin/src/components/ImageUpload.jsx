import React, { useState } from 'react'
import { Box, Button, Input, LinearProgress, Typography } from '@mui/material'
import api from '../utils/api'

export default function ImageUpload({ productId }) {
  const [file, setFile] = useState(null)
  const [loading, setLoading] = useState(false)
  const [url, setUrl] = useState('')

  const handleFile = (e) => setFile(e.target.files[0])

  const handleUpload = async () => {
    if (!file) return
    setLoading(true)
    try {
      const fd = new FormData()
      fd.append('file', file)
      if (productId) fd.append('product_id', productId)
      const { data } = await api.post('/admin/supabase/upload', fd, { headers: { 'Content-Type': 'multipart/form-data' } })
      if (data.success) setUrl(data.url)
    } catch (e) {
      console.error(e)
    } finally { setLoading(false) }
  }

  return (
    <Box sx={{ mb: 2 }}>
      <Typography variant="subtitle2">Upload product image (Supabase)</Typography>
      <Input type="file" onChange={handleFile} sx={{ display: 'block', my: 1 }} />
      <Button variant="contained" onClick={handleUpload} disabled={!file || loading} sx={{ mr: 2 }}>Upload</Button>
      {loading && <LinearProgress />}
      {url && <Box sx={{ mt: 1 }}><Typography variant="body2">Uploaded:</Typography><a href={url} target="_blank" rel="noreferrer">{url}</a></Box>}
    </Box>
  )
}
