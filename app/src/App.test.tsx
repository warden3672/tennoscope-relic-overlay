import { cleanup, render, screen, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const backend = vi.hoisted(() => ({ getSetupStatus: vi.fn(), setAccessMode: vi.fn() }))
vi.mock('./backend', () => backend)
import App from './App'

describe('Relic Values status window', () => {
  beforeEach(() => {
    vi.clearAllMocks()
    backend.getSetupStatus.mockResolvedValue({ setup_complete: true, access_mode: 'overlay', desktop_capture_action_available: false })
  })
  afterEach(cleanup)

  it('shows the automatic overlay status', async () => {
    render(<App />)
    expect(await screen.findByText('Running. Reward overlays appear automatically in Warframe.')).toBeInTheDocument()
    expect(screen.queryByRole('button')).not.toBeInTheDocument()
  })

  it('enables overlay mode on first use', async () => {
    backend.getSetupStatus.mockResolvedValue({ setup_complete: false, access_mode: null, desktop_capture_action_available: false })
    backend.setAccessMode.mockResolvedValue({ setup_complete: true, access_mode: 'overlay', desktop_capture_action_available: false })
    render(<App />)
    await userEvent.click(await screen.findByRole('button', { name: 'Enable reward overlay' }))
    await waitFor(() => expect(backend.setAccessMode).toHaveBeenCalledWith('overlay'))
    expect(await screen.findByText('Running. Reward overlays appear automatically in Warframe.')).toBeInTheDocument()
  })
})
