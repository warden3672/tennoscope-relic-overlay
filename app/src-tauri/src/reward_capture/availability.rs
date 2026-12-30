//! Shared timing policy for expensive Screen Observer backend attempts.
//!
//! Capability probes use [`LatchingAvailability`]: a success remains true for the process,
//! failures expire after a bounded interval, and retry probes admit one caller. Failed capture
//! operations use [`RetryCooldown`]: success clears the deadline, failure starts the same bounded
//! cooldown without turning a working capability into a permanent latch.

use std::sync::Mutex;
use std::time::{Duration, Instant};



/// A bounded cooldown after a failed or rate-limited operation.
///
/// Unlike [`LatchingAvailability`], success does not latch a capability answer. It clears the last
/// failure so the next ordinary operation remains eligible. [`Self::claim_retry`] atomically starts
/// the interval as it admits a caller, matching shared operations whose attempts themselves are
/// rate-limited; per-reader operations can check [`Self::retry_ready`] and record their outcome.
pub struct RetryCooldown {
    failed_at: Mutex<Option<Instant>>,
    retry_interval: Duration,
}

impl RetryCooldown {
    pub const fn new(retry_interval: Duration) -> Self {
        Self {
            failed_at: Mutex::new(None),
            retry_interval,
        }
    }

    /// Whether an operation may run now, without claiming a shared retry.
    pub fn retry_ready(&self) -> bool {
        self.retry_ready_at(Instant::now())
    }

    pub(crate) fn retry_ready_at(&self, now: Instant) -> bool {
        self.failed_at
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner())
            .is_none_or(|failed_at| now.saturating_duration_since(failed_at) >= self.retry_interval)
    }



    /// Start a cooldown from a failed operation.
    pub fn failed(&self) {
        self.failed_at(Instant::now());
    }

    pub(crate) fn failed_at(&self, now: Instant) {
        *self
            .failed_at
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner()) = Some(now);
    }

    /// Clear the failure cooldown.
    pub fn succeeded(&self) {
        *self
            .failed_at
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner()) = None;
    }
}


