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

  const markStyle = { width: 'auto', height: '0.9em', objectFit: 'contain' as const, flex: 'none' }
  return <main aria-label="Reward values" style={{
    position: 'fixed', inset: 0, background: 'transparent', pointerEvents: 'none',
    display: 'grid', gridTemplateColumns: 'repeat(' + view.reward.cards.length + ', minmax(0, 1fr))',
    fontFamily: 'Segoe UI, sans-serif', fontWeight: 700, fontSize: 'clamp(10px, 41vh, 20px)',
    color: '#f2f1ed',
  }}>
    {view.reward.cards.map((card, index) => <div key={card.name + index} style={{ position: 'relative', minWidth: 0 }}>
      {card.platinum > 0 && <span style={{
        position: 'absolute', left: '50%', top: '50%', transform: 'translate(-50%, -50%)',
        display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '0.3em', whiteSpace: 'nowrap',
        background: '#18191f', border: '1px solid #90774e', borderRadius: '0.28em',
        padding: '0.28em 0.45em', lineHeight: 1,
      }}>
        <img src={platinum} alt="Platinum" style={markStyle}/><span style={{ transform: 'translateY(-0.05em)' }}>{card.platinum}p</span>
        <span aria-hidden="true" style={{ color: '#b3a080', transform: 'translateY(-0.05em)' }}>/</span>
        <img src={ducats} alt="Ducats" style={markStyle}/><span style={{ transform: 'translateY(-0.05em)' }}>{card.ducats}d</span>
      </span>}
    </div>)}
  </main>
}
