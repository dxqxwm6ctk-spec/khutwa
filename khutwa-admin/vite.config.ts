import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vite'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    proxy: {
      // Same-origin proxy to the NestJS API so the browser never has to deal
      // with cross-origin requests in local dev (backend runs on :3000,
      // Vite dev server on :5173). Requests to /api/* are forwarded as-is —
      // the backend's global prefix is already 'api', so no path rewrite.
      '/api': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
    },
  },
})
