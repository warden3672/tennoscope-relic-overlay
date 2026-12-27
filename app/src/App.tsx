import { useEffect, useState } from 'react'
import { getSetupStatus, setAccessMode, type SetupStatus } from './backend'

export default function App() {
  const [status, setStatus] = useState<SetupStatus | null>(null)
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)

  useEffect(() => {
    let active = true
    const refresh = () => {
      getSetupStatus().then(value => {
        if (active) { setStatus(value); setError('') }
      }).catch(() => {
        if (active) setError('The local app is unavailable.')
      })
    }
    refresh()
    const timer = window.setInterval(refresh, 5000)
    return () => { active = false; window.clearInterval(timer) }
  }, [])

  async function enableOverlay() {
    setBusy(true)
    try {
      setStatus(await setAccessMode('overlay'))
      setError('')
    } catch {
      setError('Could not enable the reward overlay. Please try again.')
    } finally {
      setBusy(false)
    }
  }

  const ready = status?.setup_complete && status.access_mode === 'overlay'
  return (
    <main style={{ padding: 24, fontFamily: 'system-ui, sans-serif' }}>
      <h1 style={{ fontSize: 22, margin: '0 0 12px' }}>Relic Values</h1>
      <p>{ready ? 'Running. Reward overlays appear automatically in Warframe.' : 'Enable the reward overlay to get started.'}</p>
      {!ready && status && <button disabled={busy} onClick={enableOverlay}>{busy ? 'Enabling…' : 'Enable reward overlay'}</button>}
      {error && <p role="alert">{error}</p>}
    </main>
  )
}
