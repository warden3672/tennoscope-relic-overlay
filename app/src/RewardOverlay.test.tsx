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

  it('shows only the two values for each reward', async () => {
    backend.getView.mockResolvedValue({ reward: { cards: [
      { name: 'First', platinum: 12, ducats: 15 },
      { name: 'Second', platinum: 25, ducats: 100 },
      { name: 'Third', platinum: 0, ducats: 45 },
      { name: 'Fourth', platinum: 8, ducats: 15 },
    ] } })
    render(<RewardOverlay />)
    expect(await screen.findByRole('main', { name: 'Reward values' })).toBeInTheDocument()
    expect(screen.getAllByAltText('Platinum')).toHaveLength(4)
    expect(screen.getAllByAltText('Ducats')).toHaveLength(4)
    expect(screen.getByText('12p')).toBeInTheDocument()
    expect(screen.getByText('100d')).toBeInTheDocument()
    expect(screen.getByText('—p')).toBeInTheDocument()
    expect(screen.queryByRole('button')).not.toBeInTheDocument()
  })

  it('renders nothing when no rewards are available', async () => {
    backend.getView.mockResolvedValue({ reward: { cards: [] } })
    render(<RewardOverlay />)
    await waitFor(() => expect(backend.getView).toHaveBeenCalled())
    expect(screen.queryByRole('main')).not.toBeInTheDocument()
  })
})
