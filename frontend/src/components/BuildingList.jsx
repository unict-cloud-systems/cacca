import { useState, useEffect } from 'react'

function level(n) {
  if (n === 0) return 'zero'
  if (n < 5)   return 'low'
  if (n < 15)  return 'mid'
  return 'high'
}

export default function BuildingList({ apiUrl }) {
  const [rooms, setRooms]     = useState([])
  const [updated, setUpdated] = useState('')
  const [error, setError]     = useState(false)

  useEffect(() => {
    async function refresh() {
      try {
        const res  = await fetch(`${apiUrl}/rooms`)
        const data = await res.json()
        setRooms(data.rooms)
        setUpdated('last update: ' + new Date().toLocaleTimeString())
        setError(false)
      } catch {
        setError(true)
      }
    }
    refresh()
    const id = setInterval(refresh, 3000)
    return () => clearInterval(id)
  }, [apiUrl])

  return (
    <div className="building-page">
      <header>
        <h1>Classroom Attendance Counter Component Application</h1>
        <p>occupancy across all monitored rooms</p>
      </header>

      {error && <div className="error">Connection error – retrying…</div>}

      {!error && rooms.length === 0 && (
        <div className="empty">No rooms tracked yet.</div>
      )}

      <div className="grid">
        {rooms.map(r => (
          <div key={r.room} className={`card ${level(r.current_people)}`}>
            <div className="card-name">{r.room}</div>
            <div className="card-num">{r.current_people}</div>
            <div className="card-sub">people inside</div>
          </div>
        ))}
      </div>

      <div className="updated">{updated}</div>
    </div>
  )
}
