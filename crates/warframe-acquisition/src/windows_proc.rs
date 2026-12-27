use std::{cmp::Reverse, ffi::OsStr};

use sysinfo::{ProcessRefreshKind, ProcessesToUpdate, System};

use crate::{AcquisitionError, GameProcess, MemoryReader, ProcessDiscovery, ReadableRegion};

/// Native Windows builds run under this exact image name. The Linux backend also matches a
/// 15-character truncation because that is what `/proc/<pid>/comm` stores; Windows has no such
/// limit, so carrying that constant over would only invite a false positive.
const PROCESS_NAME: &str = "Warframe.x64.exe";

/// Detects whether the game is running. This build cannot read its memory.
pub struct WindowsProc;

impl WindowsProc {
    pub fn new() -> Self {
        Self
    }
}

impl Default for WindowsProc {
    fn default() -> Self {
        Self::new()
    }
}

impl ProcessDiscovery for WindowsProc {
    fn discover(&self) -> Result<Option<GameProcess>, AcquisitionError> {
        let mut system = System::new();
        system.refresh_processes_specifics(
            ProcessesToUpdate::All,
            true,
            ProcessRefreshKind::nothing(),
        );
        let mut candidates = system
            .processes_by_exact_name(OsStr::new(PROCESS_NAME))
            .map(|process| (process.pid().as_u32(), process.start_time()))
            .collect::<Vec<_>>();

        let selected = select_candidate(&mut candidates);
        Ok(selected)
    }
}

/// Pick the live game out of the processes sharing its image name.
///
/// Newest first, then lowest PID: a launcher relaunch leaves the dying instance visible for a
/// moment beside the one it just started, and the survivor is the new one. The old one is on its
/// way out. `start_time` is seconds since the epoch here, so newest is largest, which is what
/// `Reverse` selects. PID breaks the tie when both start within the same second.
///
/// Split out from `discover` so the ordering can be asserted without a running game; it is the one
/// part of discovery that has a wrong answer rather than an empty one.
fn select_candidate(candidates: &mut [(u32, u64)]) -> Option<GameProcess> {
    candidates.sort_unstable_by_key(|&(pid, start_time)| (Reverse(start_time), pid));
    candidates
        .first()
        .map(|&(pid, start_time)| GameProcess::identified(pid, start_time))
}

/// Every memory request fails: there is deliberately no Windows implementation.
impl MemoryReader for WindowsProc {
    fn readable_regions(
        &self,
        process: &GameProcess,
    ) -> Result<Vec<ReadableRegion>, AcquisitionError> {
        Err(AcquisitionError::MemoryReadFailed { pid: process.pid() })
    }

    fn read_at(
        &self,
        process: &GameProcess,
        _address: u64,
        _buffer: &mut [u8],
    ) -> Result<usize, AcquisitionError> {
        Err(AcquisitionError::MemoryReadFailed { pid: process.pid() })
    }
}

