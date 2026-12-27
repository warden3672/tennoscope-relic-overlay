import { cleanup, render, screen, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const backend = vi.hoisted(() => ({ getView: vi.fn() }))
const events = vi.hoisted(() => ({ listen: vi.fn() }))
vi.mock('./backend', () => backend)
vi.mock('@tauri-apps/api/event', () => events)

import RewardOverlay from './RewardOverlay'

describe('reward values overlay', () => {
  beforeEach(() => {
    vi.clearAllMocks()
    events.listen.mockResolvedValue(() => {})
  })
  afterEach(cleanup)

  it('shows combined currency marks only on priced rewards, preserving card positions', async () => {
    backend.getView.mockResolvedValue({ reward: { cards: [
      { name: 'First', platinum: 12, ducats: 15 },
      { name: 'Second', platinum: 25, ducats: 100 },
      { name: 'Forma Blueprint', platinum: 0, ducats: 0 },
      { name: 'Fourth', platinum: 8, ducats: 15 },
    ] } })
    render(<RewardOverlay />)
    const overlay = await screen.findByRole('main', { name: 'Reward values' })
    expect(screen.getAllByAltText('Platinum')).toHaveLength(3)
    expect(screen.getAllByAltText('Ducats')).toHaveLength(3)
    expect(screen.getByText('12p')).toBeInTheDocument()
    expect(screen.getByText('100d')).toBeInTheDocument()
    expect(overlay.children).toHaveLength(4)
    expect(overlay.children[2]).toBeEmptyDOMElement()
    expect(screen.queryByRole('button')).not.toBeInTheDocument()
  })

  it('renders nothing when no rewards are available', async () => {
    backend.getView.mockResolvedValue({ reward: { cards: [] } })
    render(<RewardOverlay />)
    await waitFor(() => expect(backend.getView).toHaveBeenCalled())
    expect(screen.queryByRole('main')).not.toBeInTheDocument()
  })
})
