import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    // This is the key change for Docker volume mounts!
    watch: {
      usePolling: true,
    },
    // Optional: If you need to expose the server to the network (required for some Docker setups)
    host: true,
  }
})
