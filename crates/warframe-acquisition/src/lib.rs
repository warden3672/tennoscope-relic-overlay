#![forbid(unsafe_code)]

use std::{error::Error, fmt};

use warframe_domain::InventorySnapshot;
use zeroize::Zeroizing;

mod catalog;
mod catalog_cache;
mod market;
mod mastery;
mod relic_catalog;
#[cfg(windows)]
mod windows_proc;

pub use catalog::{
    CatalogError, CatalogIndex, CatalogMetadata, ComponentKind, DucatTable, Recipe,
    RecipeComponent, RewardCatalogEntry, holding_matches_reward, reward_name_matches,
};
pub use catalog_cache::{
    CatalogCache, CatalogCacheError, CatalogFetch, CatalogLoad, CatalogLoadSource, CatalogSource,
    RELIC_CATALOG_MAX_AGE_SECS, RELIC_CATALOG_SCHEMA, RelicCatalogCache, RelicCatalogLoad,
    RelicCatalogSource, WFCD_ALL_JSON_URL, WFCD_RELICS_JSON_URL, WfcdCatalogHttp,
    WfcdRelicCatalogHttp,
};
pub use market::{
    MARKET_MIN_GAP, MarketPriceCache, MarketPriceSource, PriceLookup, RequestPacer,
    WarframeMarketHttp, WarmOutcome, lowest_sell_top, market_slug, slug_and_subtype,
};
pub use mastery::{Holdings, MasteryEvidence, MasteryLedger};
pub use relic_catalog::RelicRewardIndex;
#[cfg(windows)]
pub use windows_proc::WindowsProc;

/// A credential whose standard formatting surfaces never expose its contents.
pub struct SecretString(Zeroizing<String>);

impl SecretString {
    pub fn new(value: impl Into<String>) -> Self {
        Self(Zeroizing::new(value.into()))
    }

    #[allow(dead_code)] // Used by the scanner and transport in later adapter tasks.
    pub(crate) fn expose_secret(&self) -> &str {
        &self.0
    }
}

impl fmt::Display for SecretString {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter.write_str("[REDACTED]")
    }
}

impl fmt::Debug for SecretString {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter.write_str("SecretString([REDACTED])")
    }
}

pub struct InventoryAuthorization {
    account_id: SecretString,
    nonce: SecretString,
}

impl InventoryAuthorization {
    pub fn new(account_id: impl Into<String>, nonce: impl Into<String>) -> Self {
        Self {
            account_id: SecretString::new(account_id),
            nonce: SecretString::new(nonce),
        }
    }


    #[allow(dead_code)] // Used by the transport in a later adapter task.
    pub(crate) fn account_id(&self) -> &str {
        self.account_id.expose_secret()
    }

    #[allow(dead_code)] // Used by the transport in a later adapter task.
    pub(crate) fn nonce(&self) -> &str {
        self.nonce.expose_secret()
    }
}

impl fmt::Debug for InventoryAuthorization {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter
            .debug_struct("InventoryAuthorization")
            .field("account_id", &self.account_id)
            .field("nonce", &self.nonce)
            .finish()
    }
}

#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
pub struct GameProcess {
    pid: u32,
    start_time_ticks: Option<u64>,
}

impl GameProcess {
    pub const fn new(pid: u32) -> Self {
        Self {
            pid,
            start_time_ticks: None,
        }
    }

    pub const fn pid(self) -> u32 {
        self.pid
    }

    pub(crate) const fn identified(pid: u32, start_time_ticks: u64) -> Self {
        Self {
            pid,
            start_time_ticks: Some(start_time_ticks),
        }
    }

    /// Only the procfs backend reads this back: on Windows the live `PROCESS_VM_READ` handle is
    /// what pins the PID, so the value is recorded for identity but never compared.
    #[cfg_attr(not(target_os = "linux"), allow(dead_code))]
    pub(crate) const fn start_time_ticks(self) -> Option<u64> {
        self.start_time_ticks
    }
}

#[derive(Clone, Copy, Debug, Eq, Ord, PartialEq, PartialOrd)]
pub enum RegionScanPriority {
    FileBacked,
    Anonymous,
    WritablePrivateFileBacked,
    WritableAnonymous,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct ReadableRegion {
    start: u64,
    len: usize,
    scan_priority: RegionScanPriority,
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct MemorySnapshotRegion {
    start: u64,
    bytes: Vec<u8>,
    scan_priority: RegionScanPriority,
}

impl MemorySnapshotRegion {
    pub fn new(start: u64, bytes: Vec<u8>, scan_priority: RegionScanPriority) -> Self {
        Self {
            start,
            bytes,
            scan_priority,
        }
    }

    pub const fn start(&self) -> u64 {
        self.start
    }
    pub fn bytes(&self) -> &[u8] {
        &self.bytes
    }
    pub const fn scan_priority(&self) -> RegionScanPriority {
        self.scan_priority
    }
}

impl ReadableRegion {
    pub const fn new(start: u64, len: usize) -> Self {
        Self::classified(start, len, RegionScanPriority::Anonymous)
    }

    pub const fn classified(start: u64, len: usize, scan_priority: RegionScanPriority) -> Self {
        Self {
            start,
            len,
            scan_priority,
        }
    }

    pub const fn start(self) -> u64 {
        self.start
    }

    pub const fn len(self) -> usize {
        self.len
    }

    pub const fn is_empty(self) -> bool {
        self.len == 0
    }

    pub const fn scan_priority(self) -> RegionScanPriority {
        self.scan_priority
    }
}

pub trait ProcessDiscovery {
    fn discover(&self) -> Result<Option<GameProcess>, AcquisitionError>;

    /// Whether the Warframe launcher (not the game itself) is currently visible. Only meaningful
    /// when `discover` returns `Ok(None)`. It exists to tell "waiting for the launcher" apart
    /// from "nothing is open at all". Defaults to `false` since only the Linux backend can tell.
    fn launcher_present(&self) -> bool {
        false
    }
}
impl<T: ProcessDiscovery + ?Sized> ProcessDiscovery for &T {
    fn discover(&self) -> Result<Option<GameProcess>, AcquisitionError> {
        (**self).discover()
    }
    fn launcher_present(&self) -> bool {
        (**self).launcher_present()
    }
}

pub trait MemoryReader {
    fn readable_regions(
        &self,
        process: &GameProcess,
    ) -> Result<Vec<ReadableRegion>, AcquisitionError>;

    fn read_at(
        &self,
        process: &GameProcess,
        address: u64,
        buffer: &mut [u8],
    ) -> Result<usize, AcquisitionError>;

    fn reset_recent_writes(&self, _process: &GameProcess) -> Result<(), AcquisitionError> {
        Ok(())
    }

    fn recently_written_regions(
        &self,
        process: &GameProcess,
    ) -> Result<Vec<ReadableRegion>, AcquisitionError> {
        self.readable_regions(process)
    }

    fn recently_written_snapshot(
        &self,
        _process: &GameProcess,
    ) -> Result<Option<Vec<MemorySnapshotRegion>>, AcquisitionError> {
        Ok(None)
    }

    fn readable_region_containing(
        &self,
        process: &GameProcess,
        address: u64,
    ) -> Result<Option<ReadableRegion>, AcquisitionError> {
        Ok(self.readable_regions(process)?.into_iter().find(|region| {
            address >= region.start()
                && address < region.start().saturating_add(region.len() as u64)
        }))
    }
}
impl<T: MemoryReader + ?Sized> MemoryReader for &T {
    fn readable_regions(
        &self,
        process: &GameProcess,
    ) -> Result<Vec<ReadableRegion>, AcquisitionError> {
        (**self).readable_regions(process)
    }
    fn read_at(
        &self,
        process: &GameProcess,
        address: u64,
        buffer: &mut [u8],
    ) -> Result<usize, AcquisitionError> {
        (**self).read_at(process, address, buffer)
    }
    fn reset_recent_writes(&self, process: &GameProcess) -> Result<(), AcquisitionError> {
        (**self).reset_recent_writes(process)
    }
    fn recently_written_regions(
        &self,
        process: &GameProcess,
    ) -> Result<Vec<ReadableRegion>, AcquisitionError> {
        (**self).recently_written_regions(process)
    }
    fn recently_written_snapshot(
        &self,
        process: &GameProcess,
    ) -> Result<Option<Vec<MemorySnapshotRegion>>, AcquisitionError> {
        (**self).recently_written_snapshot(process)
    }
    fn readable_region_containing(
        &self,
        process: &GameProcess,
        address: u64,
    ) -> Result<Option<ReadableRegion>, AcquisitionError> {
        (**self).readable_region_containing(process, address)
    }
}

pub trait InventoryTransport {
    fn fetch(&self, authorization: &InventoryAuthorization) -> Result<Vec<u8>, AcquisitionError>;
}

pub trait SnapshotDecoder {
    fn decode(&self, response: &[u8]) -> Result<InventorySnapshot, AcquisitionError>;
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum AcquisitionError {
    GameNotRunning,
    LauncherRunning,
    ProcessDiscoveryFailed,
    MemoryPermissionDenied { pid: u32 },
    MemoryReadFailed { pid: u32 },
    ProcessExited { pid: u32 },
    AuthorizationNotFound,
    AuthorizationAmbiguous,
    AuthorizationUnconfirmed,
    InventoryRequestFailed,
    InventoryResponseTooLarge,
    SnapshotInvalid,
    UnsuccessfulHealth,
}

impl fmt::Display for AcquisitionError {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::GameNotRunning => formatter.write_str("Warframe is not running"),
            Self::LauncherRunning => {
                formatter.write_str("Warframe launcher is open, waiting for the game to launch")
            }
            Self::ProcessDiscoveryFailed => {
                formatter.write_str("Warframe process discovery failed")
            }
            Self::MemoryPermissionDenied { pid } => {
                write!(
                    formatter,
                    "permission denied while reading Warframe process {pid}; run the helper as the same user/UID and check Yama ptrace settings and sandbox permissions"
                )
            }
            Self::MemoryReadFailed { pid } => {
                write!(formatter, "failed to read Warframe process {pid}")
            }
            Self::ProcessExited { pid } => {
                write!(
                    formatter,
                    "Warframe process {pid} exited during memory acquisition"
                )
            }
            Self::AuthorizationNotFound => {
                formatter.write_str("inventory authorization was not found")
            }
            Self::AuthorizationAmbiguous => {
                formatter.write_str("multiple inventory authorizations were found")
            }
            Self::AuthorizationUnconfirmed => formatter
                .write_str("inventory authorization could not be confirmed from a partial scan"),
            Self::InventoryRequestFailed => formatter.write_str("inventory request failed"),
            Self::InventoryResponseTooLarge => {
                formatter.write_str("inventory response exceeded the size limit")
            }
            Self::SnapshotInvalid => formatter.write_str("inventory snapshot was invalid"),
            Self::UnsuccessfulHealth => {
                formatter.write_str("a successful acquisition cannot contain failed health")
            }
        }
    }
}

impl Error for AcquisitionError {}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum AcquisitionStage {
    GameDiscovery,
    MemoryPermission,
    AuthorizationDiscovery,
    EndpointFetch,
    SchemaValidation,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum StageState {
    Ready,
    Idle,
    Degraded,
    Failed,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum AcquisitionDiagnostic {
    Ready,
    GameNotRunning,
    LauncherRunning,
    ProcessDiscoveryFailed,
    MemoryPermissionDenied,
    MemoryReadFailed,
    AuthorizationNotFound,
    AuthorizationAmbiguous,
    AuthorizationUnconfirmed,
    InventoryRequestFailed,
    InventoryResponseTooLarge,
    SnapshotInvalid,
}

impl fmt::Display for AcquisitionDiagnostic {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        let message = match self {
            Self::Ready => "ready",
            Self::GameNotRunning => "Warframe is not running",
            Self::LauncherRunning => "Warframe launcher is open, waiting for the game to launch",
            Self::ProcessDiscoveryFailed => "Warframe process discovery failed",
            Self::MemoryPermissionDenied => "permission to read Warframe memory was denied",
            Self::MemoryReadFailed => "Warframe memory could not be read",
            Self::AuthorizationNotFound => "inventory authorization was not found",
            Self::AuthorizationAmbiguous => "multiple inventory authorizations were found",
            Self::AuthorizationUnconfirmed => {
                "inventory authorization could not be confirmed from a partial scan"
            }
            Self::InventoryRequestFailed => "inventory request failed",
            Self::InventoryResponseTooLarge => "inventory response exceeded the size limit",
            Self::SnapshotInvalid => "inventory snapshot was invalid",
        };
        formatter.write_str(message)
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct StageHealth {
    stage: AcquisitionStage,
    state: StageState,
    diagnostic: AcquisitionDiagnostic,
}

impl StageHealth {
    pub const fn ready(stage: AcquisitionStage) -> Self {
        Self {
            stage,
            state: StageState::Ready,
            diagnostic: AcquisitionDiagnostic::Ready,
        }
    }

    pub const fn for_diagnostic(diagnostic: AcquisitionDiagnostic) -> Option<Self> {
        let (stage, state) = match diagnostic {
            AcquisitionDiagnostic::Ready => return None,
            AcquisitionDiagnostic::GameNotRunning | AcquisitionDiagnostic::LauncherRunning => {
                (AcquisitionStage::GameDiscovery, StageState::Idle)
            }
            AcquisitionDiagnostic::ProcessDiscoveryFailed => {
                (AcquisitionStage::GameDiscovery, StageState::Failed)
            }
            AcquisitionDiagnostic::MemoryPermissionDenied
            | AcquisitionDiagnostic::MemoryReadFailed => {
                (AcquisitionStage::MemoryPermission, StageState::Failed)
            }
            AcquisitionDiagnostic::AuthorizationNotFound
            | AcquisitionDiagnostic::AuthorizationUnconfirmed => (
                AcquisitionStage::AuthorizationDiscovery,
                StageState::Degraded,
            ),
            AcquisitionDiagnostic::AuthorizationAmbiguous => {
                (AcquisitionStage::AuthorizationDiscovery, StageState::Failed)
            }
            AcquisitionDiagnostic::InventoryRequestFailed
            | AcquisitionDiagnostic::InventoryResponseTooLarge => {
                (AcquisitionStage::EndpointFetch, StageState::Failed)
            }
            AcquisitionDiagnostic::SnapshotInvalid => {
                (AcquisitionStage::SchemaValidation, StageState::Failed)
            }
        };
        Some(Self {
            stage,
            state,
            diagnostic,
        })
    }

    pub const fn stage(self) -> AcquisitionStage {
        self.stage
    }

    pub const fn state(self) -> StageState {
        self.state
    }

    pub const fn diagnostic(self) -> AcquisitionDiagnostic {
        self.diagnostic
    }
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct AcquisitionHealth {
    stages: Vec<StageHealth>,
}

impl AcquisitionHealth {
    pub fn new(stages: Vec<StageHealth>) -> Self {
        Self { stages }
    }

    pub fn successful() -> Self {
        const REQUIRED_STAGES: [AcquisitionStage; 5] = [
            AcquisitionStage::GameDiscovery,
            AcquisitionStage::MemoryPermission,
            AcquisitionStage::AuthorizationDiscovery,
            AcquisitionStage::EndpointFetch,
            AcquisitionStage::SchemaValidation,
        ];
        Self {
            stages: REQUIRED_STAGES
                .into_iter()
                .map(StageHealth::ready)
                .collect(),
        }
    }

    pub fn stages(&self) -> &[StageHealth] {
        &self.stages
    }

    pub fn has_failed_stage(&self) -> bool {
        self.stages
            .iter()
            .any(|stage| stage.state == StageState::Failed)
    }

    pub fn is_successful(&self) -> bool {
        self == &Self::successful()
    }
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct AcquisitionResult {
    snapshot: InventorySnapshot,
    health: AcquisitionHealth,
    mastery_facts: MasteryFacts,
}

impl AcquisitionResult {
    pub fn new(
        snapshot: InventorySnapshot,
        health: AcquisitionHealth,
    ) -> Result<Self, AcquisitionError> {
        if !health.is_successful() {
            return Err(AcquisitionError::UnsuccessfulHealth);
        }
        Ok(Self {
            snapshot,
            health,
            mastery_facts: MasteryFacts::default(),
        })
    }

    /// The affinity and pending builds the decoded inventory reported. Empty unless set:
    /// results built without a decode carry no facts.
    pub fn with_mastery_facts(mut self, facts: MasteryFacts) -> Self {
        self.mastery_facts = facts;
        self
    }

    pub fn mastery_facts(&self) -> &MasteryFacts {
        &self.mastery_facts
    }

    pub fn snapshot(&self) -> &InventorySnapshot {
        &self.snapshot
    }

    pub fn health(&self) -> &AcquisitionHealth {
        &self.health
    }
}

/// What the inventory says that the snapshot does not keep in this shape: affinity per item, and
/// builds waiting in the foundry keyed by recipe. Held in memory for this run only; the snapshot
/// carries the build counts on its blueprint rows.
#[derive(Clone, Debug, Default, Eq, PartialEq)]
pub struct MasteryFacts {
    xp: BTreeMap<String, u64>,
    pending: BTreeMap<String, u32>,
}
impl MasteryFacts {
    pub fn from_parts(xp: BTreeMap<String, u64>, pending: BTreeMap<String, u32>) -> Self {
        Self { xp, pending }
    }

    /// The affinity the inventory reports for an item, or 0 when it reports none.
    pub fn xp(&self, item: &str) -> u64 {
        self.xp.get(item).copied().unwrap_or(0)
    }

    /// Builds the read could count, even when another build of this recipe was unreadable.
    pub fn pending(&self, recipe: &str) -> u32 {
        self.pending.get(recipe).copied().unwrap_or(0)
    }
}
/// The rank an item's affinity reaches, capped at its max rank; `None` for categories without
/// mastery. Rank r costs r² times the rank-1 threshold that `mastery_threshold` defines.
pub fn mastery_rank(category: Category, xp: u64, max_rank: u32) -> Option<u32> {
    let affinity_per_rank_squared = mastery_threshold(category, 1)?;
    Some(max_rank.min((xp / affinity_per_rank_squared).isqrt() as u32))
}
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct RewardNeedle {
    choice_name: String,
    display_name: Vec<u8>,
    internal_paths: Vec<Vec<u8>>,
}
/// The intact listing behind a refined relic's market name: `Axi A1 Relic (Radiant)` to
/// `Axi A1 Relic`, and `None` for anything that is not a refined relic.
///
/// The parenthetical is only read off a name already ending in ` Relic`, so it cannot mistake a
/// market name that carries brackets of its own (`Rifle Riven Mod (Veiled)`) for a refinement.
pub fn relic_base(market_name: &str) -> Option<&str> {
    let (base, refinement) = market_name.split_once(" (")?;
    (base.ends_with(RELIC_SUFFIX) && refinement.ends_with(')')).then_some(base)
}
const RELIC_SUFFIX: &str = " Relic";

use std::collections::BTreeMap;
use warframe_domain::Category;

impl RewardNeedle {
    pub fn new<const N: usize>(
        choice_name: impl Into<String>,
        paths: [&str; N],
    ) -> Result<Self, AcquisitionError> {
        Self::from_paths(choice_name, paths.into_iter().map(str::to_owned).collect())
    }

    pub fn from_paths(
        choice_name: impl Into<String>,
        paths: Vec<String>,
    ) -> Result<Self, AcquisitionError> {
        let choice_name = choice_name.into();
        if choice_name.trim().is_empty() || paths.iter().any(|path| path.trim().is_empty()) {
            return Err(AcquisitionError::SnapshotInvalid);
        }
        Ok(Self {
            display_name: choice_name.as_bytes().to_vec(),
            choice_name,
            internal_paths: paths.into_iter().map(String::into_bytes).collect(),
        })
    }

    pub fn choice_name(&self) -> &str {
        &self.choice_name
    }

    pub fn internal_paths(&self) -> &[Vec<u8>] {
        &self.internal_paths
    }
}
fn mastery_threshold(category: Category, max_rank: u32) -> Option<u64> {
    let max_rank = u64::from(max_rank);
    let affinity_per_rank_squared = match category {
        Category::Frame | Category::Companion | Category::Vehicle => 1_000_u64,
        Category::Weapon => 500_u64,
        Category::PrimePart
        | Category::Relic
        | Category::Resource
        | Category::Blueprint
        | Category::Mod
        | Category::Arcane => {
            return None;
        }
    };
    affinity_per_rank_squared
        .checked_mul(max_rank)?
        .checked_mul(max_rank)
}

#[derive(Clone)]
pub struct AcquisitionFailure {
    error: AcquisitionError,
    health: AcquisitionHealth,
}
impl AcquisitionFailure {
    pub fn from_error(error: AcquisitionError) -> Self {
        let diagnostic = match error {
            AcquisitionError::GameNotRunning => AcquisitionDiagnostic::GameNotRunning,
            AcquisitionError::LauncherRunning => AcquisitionDiagnostic::LauncherRunning,
            AcquisitionError::ProcessDiscoveryFailed | AcquisitionError::ProcessExited { .. } => {
                AcquisitionDiagnostic::ProcessDiscoveryFailed
            }
            AcquisitionError::MemoryPermissionDenied { .. } => {
                AcquisitionDiagnostic::MemoryPermissionDenied
            }
            AcquisitionError::MemoryReadFailed { .. } => AcquisitionDiagnostic::MemoryReadFailed,
            AcquisitionError::AuthorizationNotFound => AcquisitionDiagnostic::AuthorizationNotFound,
            AcquisitionError::AuthorizationUnconfirmed => {
                AcquisitionDiagnostic::AuthorizationUnconfirmed
            }
            AcquisitionError::AuthorizationAmbiguous => {
                AcquisitionDiagnostic::AuthorizationAmbiguous
            }
            AcquisitionError::InventoryRequestFailed => {
                AcquisitionDiagnostic::InventoryRequestFailed
            }
            AcquisitionError::InventoryResponseTooLarge => {
                AcquisitionDiagnostic::InventoryResponseTooLarge
            }
            AcquisitionError::SnapshotInvalid | AcquisitionError::UnsuccessfulHealth => {
                AcquisitionDiagnostic::SnapshotInvalid
            }
        };
        let stage =
            StageHealth::for_diagnostic(diagnostic).expect("failure diagnostic has a stage");
        Self {
            error,
            health: AcquisitionHealth::new(vec![stage]),
        }
    }

    pub const fn error(&self) -> AcquisitionError {
        self.error
    }
    pub const fn health(&self) -> &AcquisitionHealth {
        &self.health
    }

    #[doc(hidden)]
    pub fn for_test(error: AcquisitionError) -> Self {
        Self::from_error(error)
    }
}

impl std::fmt::Display for AcquisitionFailure {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        self.error.fmt(f)
    }
}
