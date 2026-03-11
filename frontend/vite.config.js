import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  // In dev mode proxy /config to the express server (port 3001 during dev)
  server: {
    proxy: {
      '/config': 'http://localhost:3001',
    },
  },
})
