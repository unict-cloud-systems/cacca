import express from 'express'
import { fileURLToPath } from 'url'
import { dirname, join } from 'path'

const __dirname = dirname(fileURLToPath(import.meta.url))
const app = express()

const PORT    = process.env.PORT    || 3000
const MODE    = process.env.MODE    || 'room'
const ROOM    = process.env.ROOM    || 'default'
const API_URL = process.env.API_URL || 'http://localhost:8000'

// Runtime config endpoint consumed by the React app
app.get('/config', (_req, res) => {
  res.json({ mode: MODE, room: ROOM, apiUrl: API_URL })
})

// Serve built React app
app.use(express.static(join(__dirname, 'dist')))

// SPA fallback
app.get('*', (_req, res) => {
  res.sendFile(join(__dirname, 'dist', 'index.html'))
})

app.listen(PORT, () => {
  console.log(`C.A.C.C.A frontend — MODE=${MODE} ROOM=${ROOM} PORT=${PORT}`)
})
