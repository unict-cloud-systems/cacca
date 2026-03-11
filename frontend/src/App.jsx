import { useState, useEffect } from 'react'
import RoomMonitor from './components/RoomMonitor.jsx'
import BuildingList from './components/BuildingList.jsx'

export default function App() {
  const [config, setConfig] = useState(null)

  useEffect(() => {
    fetch('/config')
      .then(r => r.json())
      .then(setConfig)
      .catch(() => setConfig({ mode: 'room', room: 'default', apiUrl: '' }))
  }, [])

  if (!config) return <div className="loading">Loading…</div>

  return config.mode === 'building'
    ? <BuildingList apiUrl={config.apiUrl} />
    : <RoomMonitor  apiUrl={config.apiUrl} room={config.room} />
}
