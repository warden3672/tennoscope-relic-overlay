import { useEffect, useRef, useState } from 'react'
import { listen, type UnlistenFn } from '@tauri-apps/api/event'
import { getView, type AppView } from './backend'
import platinum from './assets/platinum.png'
import ducats from './assets/ducats.png'

export default function RewardOverlay() {
  const [view, setView] = useState<AppView | null>(null)
  const [error, setError] = useState(false)
  const generation = useRef(0)

  useEffect(() => {
    document.documentElement.classList.add('overlay-mode')
    let active = true
    let timer: ReturnType<typeof setTimeout> | undefined
    let unlisten: UnlistenFn | undefined
    const refresh = async () => {
      const request = ++generation.current
      try {
        const next = await getView()
        if (active && request === generation.current) { setView(next); setError(false) }
      } catch {
        if (active && request === generation.current) setError(true)
      }
    }
    const poll = async () => {
      await refresh()
      if (active) timer = setTimeout(poll, 1500)
    }
    void listen('reward-updated', () => { void refresh() }).then(stop => {
      if (active) unlisten = stop
      else stop()
    })
    void poll()
    return () => { active = false; generation.current += 1; unlisten?.(); document.documentElement.classList.remove('overlay-mode'); if (timer) clearTimeout(timer) }
  }, [])

  if (error || !view || !view.reward.cards.length) return null

  return <main aria-label="Reward values" style={{
    position: 'fixed', inset: 0, background: 'transparent', pointerEvents: 'none',
    display: 'grid', gridTemplateColumns: 'repeat(' + view.reward.cards.length + ', minmax(0, 1fr))',
    fontFamily: 'Segoe UI, sans-serif', fontWeight: 700, fontSize: 'clamp(10px, 42vh, 24px)',
    color: '#fff', textShadow: '0 1px 2px #000, 1px 1px 3px #000',
  }}>
    {view.reward.cards.map((card, index) => <div key={card.name + index} style={{ position: 'relative', minWidth: 0 }}>
      <span style={{ position: 'absolute', left: '26%', top: '50%', transform: 'translate(-50%, -50%)', display: 'flex', alignItems: 'center', gap: 3, whiteSpace: 'nowrap' }}>
        <img src={platinum} alt="Platinum" style={{ width: '1em', height: '1em', objectFit: 'contain' }}/>
        {card.platinum > 0 ? card.platinum + 'p' : '—p'}
      </span>
      <span style={{ position: 'absolute', left: '75%', top: '50%', transform: 'translate(-50%, -50%)', display: 'flex', alignItems: 'center', gap: 3, whiteSpace: 'nowrap' }}>
        <img src={ducats} alt="Ducats" style={{ width: '1em', height: '1em', objectFit: 'contain' }}/>
        {card.ducats + 'd'}
      </span>
    </div>)}
  </main>
}
