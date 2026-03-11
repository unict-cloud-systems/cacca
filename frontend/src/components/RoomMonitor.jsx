import { useState, useEffect } from 'react'

function level(n) {
  if (n === 0) return 'zero'
  if (n < 5)   return 'low'
  if (n < 15)  return 'mid'
  return 'high'
}

export default function RoomMonitor({ apiUrl, room }) {
  const [count, setCount]     = useState(null)
  const [updated, setUpdated] = useState('')
  const [error, setError]     = useState(false)

  useEffect(() => {
    async function refresh() {
      try {
        const res  = await fetch(`${apiUrl}/?room=${encodeURIComponent(room)}`)
        const data = await res.json()
        setCount(data.current_people)
        setUpdated('last update: ' + new Date().toLocaleTimeString())
        setError(false)
      } catch {
        setError(true)
      }
    }
    refresh()
    const id = setInterval(refresh, 3000)
    return () => clearInterval(id)
  }, [apiUrl, room])

  const n   = count ?? 0
  const lvl = level(n)

  return (
    <div className="room-page">
      <h1>Classroom Attendance Counter Component Application</h1>
      <div className="room-name">{room}</div>
      <div className={`count ${lvl}`}>
        {error ? '?' : count === null ? '–' : n}
      </div>
      <div className="label">people currently inside</div>
      <div className="updated">{updated}</div>
    </div>
  )
}
