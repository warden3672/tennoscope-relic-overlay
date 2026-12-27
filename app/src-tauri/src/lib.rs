#![forbid(unsafe_code)]

use std::{
    fs,
    io::Write,
    path::{Path, PathBuf},
    sync::{
        Arc, Mutex,
        atomic::{AtomicBool, AtomicU64, Ordering},
    },
    thread::JoinHandle,
    time::{Instant, SystemTime, UNIX_EPOCH},
};

use app_core::{AcquisitionPort, AppCore, AppView};
use atomicwrites::{AtomicFile, OverwriteBehavior};
use serde::{Deserialize, Serialize};
use tauri::{AppHandle, Manager, State};
use warframe_acquisition::{
    CollectionPriceCache,
    MarketPriceCache, RelicsRunHttp, dump_is_current, latest_dump,
};

#[cfg(windows)]
use warframe_acquisition::WindowsProc as GameMemory;

mod access;
#[cfg(target_os = "linux")]
pub mod linux_renderer;
mod monitor;
mod overlay_window;
mod preferences;
mod reward_capture;
mod reward_log;
mod reward_observer;
mod reward_ocr;
mod reward_recognition;
mod reward_source;
pub use access::{AccessMode, AccessPolicy};


pub use overlay_window::{
    OverlayGeometry, WindowRect, kiosk_overlay_geometry, placement_notice, reward_overlay_geometry,
};
pub use preferences::Preferences;
pub use reward_capture::x11::{largest_warframe_window, warframe_window_from_xwininfo_tree};
pub use reward_log::{RewardLogEvent, RewardLogMachine};
pub use reward_observer::{RewardObservation, RewardObserverState};
pub use reward_ocr::{
    MAX_CARDS, ScreenRewardSource, TESSERACT_EXECUTABLE, best_card_match, card_block_left,
    card_block_width, luma, normalize_contrast, ocr_crop, prepare_crop, read_cards, read_cards_in,
    tesseract_program, threshold_inverted,
};
pub use reward_recognition::{
    FailureTrace, RecognitionTiming, RecognitionUpdate, RecognizedRewards, RewardPublication,
    RewardRecognition,
};
pub use reward_source::{
    BoundMemoryRewardSource, CardCandidates, LiveMemoryRewardState, MemoryRewardSource,
    RewardChoiceSet, RewardChoiceSource, RewardSourceCoordinator, RewardSourceDiagnostic,
    RewardSourceResult, VisualRewardSource,
};

#[derive(Clone, Debug, Default, Deserialize, Serialize)]
pub struct SetupStatus {
    pub setup_complete: bool,
    pub access_mode: Option<AccessMode>,
    pub desktop_capture_action_available: bool,
}

#[derive(Deserialize)]
struct PersistedSetupStatus {
    #[serde(default)]
    access_mode: Option<AccessMode>,
    #[serde(default)]
    risk_accepted: Option<bool>,
}
struct ActiveMonitor {
    policy: AccessPolicy,
    generation: monitor::MonitorGeneration,
    handle: JoinHandle<()>,
}

struct MonitorLifecycle {
    current_generation: Arc<AtomicU64>,
    next_generation: u64,
    active: Option<ActiveMonitor>,
}

impl Default for MonitorLifecycle {
    fn default() -> Self {
        Self {
            current_generation: Arc::new(AtomicU64::new(0)),
            next_generation: 1,
            active: None,
        }
    }
}

impl MonitorLifecycle {
    fn policy(&self) -> Option<AccessPolicy> {
        self.active.as_ref().map(|active| active.policy)
    }

    fn stop(&mut self) -> Result<(), String> {
        let Some(active) = self.active.take() else {
            return Ok(());
        };
        self.current_generation.fetch_add(1, Ordering::AcqRel);
        active.generation.request_stop();
        active.handle.thread().unpark();
        active
            .handle
            .join()
            .map_err(|_| "game monitor failed during shutdown".to_owned())
    }

    fn start(
        &mut self,
        shared: SharedRuntime,
        app: AppHandle,
        policy: AccessPolicy,
    ) -> Result<(), String> {
        if self
            .active
            .as_ref()
            .is_some_and(|active| active.policy == policy)
        {
            return Ok(());
        }
        let id = self.next_generation;
        self.next_generation = self.next_generation.saturating_add(1);
        let generation = monitor::MonitorGeneration::new(id, Arc::clone(&self.current_generation));
        let worker_generation = generation.clone();
        let handle = std::thread::Builder::new()
            .name(format!("game-monitor-{id}"))
            .spawn(move || monitor::run(shared, app, policy, worker_generation))
            .map_err(|_| "game monitor could not be started".to_owned())?;
        self.active = Some(ActiveMonitor {
            policy,
            generation,
            handle,
        });
        Ok(())
    }
}

#[derive(Clone, Default)]
struct TransitionGate(Arc<AtomicBool>);

impl TransitionGate {
    fn begin(&self) -> Result<MonitorTransitionGuard, String> {
        self.0
            .compare_exchange(false, true, Ordering::AcqRel, Ordering::Acquire)
            .map_err(|_| "access mode is already changing".to_owned())?;
        Ok(MonitorTransitionGuard {
            transition_in_progress: Arc::clone(&self.0),
        })
    }

    fn is_active(&self) -> bool {
        self.0.load(Ordering::Acquire)
    }
}

struct MonitorTransitionGuard {
    transition_in_progress: Arc<AtomicBool>,
}

impl Drop for MonitorTransitionGuard {
    fn drop(&mut self) {
        self.transition_in_progress.store(false, Ordering::Release);
    }
}

enum SetupPersistenceSnapshot {
    Missing,
    Bytes(Vec<u8>),
}

impl SetupPersistenceSnapshot {
    fn capture(path: &Path) -> Result<Self, String> {
        match fs::read(path) {
            Ok(bytes) => Ok(Self::Bytes(bytes)),
            Err(error) if error.kind() == std::io::ErrorKind::NotFound => Ok(Self::Missing),
            Err(_) => Err("setup status could not be saved".to_owned()),
        }
    }

    fn restore(&self, path: &Path) -> Result<(), String> {
        match self {
            Self::Missing => match fs::remove_file(path) {
                Ok(()) => Ok(()),
                Err(error) if error.kind() == std::io::ErrorKind::NotFound => Ok(()),
                Err(_) => Err("setup status could not be restored".to_owned()),
            },
            Self::Bytes(bytes) => {
                if let Some(parent) = path.parent() {
                    fs::create_dir_all(parent)
                        .map_err(|_| "setup status could not be restored".to_owned())?;
                }
                AtomicFile::new(path, OverwriteBehavior::AllowOverwrite)
                    .write(|file| file.write_all(bytes).and_then(|_| file.sync_all()))
                    .map_err(|_| "setup status could not be restored".to_owned())
            }
        }
    }
}

#[derive(Serialize)]
struct StoredAccessMode {
    access_mode: AccessMode,
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct LocalPaths {
    pub setup: PathBuf,
    pub database: PathBuf,
    pub preferences: PathBuf,
}

pub fn resolve_local_paths(app_data: &Path) -> LocalPaths {
    LocalPaths {
        setup: app_data.join("tennoscope-setup.json"),
        database: app_data.join("tennoscope.sqlite3"),
        preferences: app_data.join("tennoscope-preferences.json"),
    }
}

pub fn read_setup_status(path: &Path) -> Result<SetupStatus, String> {
    match fs::read(path) {
        Ok(bytes) => Ok(serde_json::from_slice::<PersistedSetupStatus>(&bytes)
            .ok()
            .and_then(|stored| {
                stored.access_mode.or_else(|| {
                    stored
                        .risk_accepted
                        .is_some_and(|accepted| accepted)
                        .then_some(AccessMode::Full)
                })
            })
            .map_or_else(SetupStatus::default, |mode| SetupStatus {
                setup_complete: true,
                access_mode: Some(mode),
                ..SetupStatus::default()
            })),
        Err(error) if error.kind() == std::io::ErrorKind::NotFound => Ok(SetupStatus::default()),
        // The access decision is an authorization input. An unreadable file still fails closed
        // to incomplete instead of preventing the local desktop companion from opening, but the
        // fault is logged so permission or disk errors are not mistaken for a fresh install.
        Err(error) => {
            log::warn!("setup: status unreadable ({}), starting incomplete", error);
            Ok(SetupStatus::default())
        }
    }
}

pub fn save_access_mode(path: &Path, access_mode: AccessMode) -> Result<SetupStatus, String> {
    let serialized = serde_json::to_vec(&StoredAccessMode { access_mode })
        .map_err(|_| "setup status could not be saved")?;
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|_| "setup status could not be saved")?;
    }
    AtomicFile::new(path, OverwriteBehavior::AllowOverwrite)
        .write(|file| file.write_all(&serialized).and_then(|_| file.sync_all()))
        .map_err(|_| "setup status could not be saved")?;
    Ok(SetupStatus {
        setup_complete: true,
        access_mode: Some(access_mode),
        ..SetupStatus::default()
    })
}

#[derive(Clone, Copy, Debug)]
struct CaptureSetupInput {
    game_running: bool,
    x11_game_window: bool,
    wlroots_available: bool,
    kwin_available: bool,
    portal_session_live: bool,
}

fn desktop_capture_action_available(input: CaptureSetupInput) -> bool {
    let capture_ready = input.x11_game_window
        || input.wlroots_available
        || input.kwin_available
        || input.portal_session_live;
    input.game_running && !capture_ready
}

fn current_setup_status(stored: SetupStatus, game_running: bool) -> SetupStatus {
    let mut input = CaptureSetupInput {
        game_running,
        x11_game_window: false,
        wlroots_available: false,
        kwin_available: false,
        portal_session_live: false,
    };
    if game_running {
        input.x11_game_window = reward_capture::x11_game_window_available();
        #[cfg(target_os = "linux")]
        if !input.x11_game_window {
            input.wlroots_available = reward_capture::direct::available();
            input.kwin_available =
                !input.wlroots_available && reward_capture::kwin::available_cached();
            input.portal_session_live = !input.wlroots_available
                && !input.kwin_available
                && reward_capture::portal::PortalCapture::has_live_session();
        }
    }
    SetupStatus {
        desktop_capture_action_available: stored
            .access_mode
            .is_some_and(|mode| mode.policy().capture_screen)
            && desktop_capture_action_available(input),
        ..stored
    }
}

pub fn contains_inventory_sync_trigger(bytes: &[u8]) -> bool {
    bytes.split(|byte| *byte == b'\n').any(|line| {
        line.windows(b"Inventory sync done".len())
            .any(|window| window == b"Inventory sync done")
    })
}

/// The presence socket and the two answers that only mean anything beside it: whether presence is
/// following the game reader, and what the socket was last asked to hold.
///
/// Kept together because no caller has ever wanted one without the others: a status change is a
/// socket write and a new `wanted` in the same breath, and going offline is all three at once.
#[derive(Default)]
struct PresenceHold {
    /// Open only while a status is being held. Dropping it is how this application goes offline:
    /// warframe.market has no settable `offline`, and a client that stays connected claiming
    /// `invisible` is still a client the server counts as connected.
    link: Option<warframe_status::StatusLink>,
    /// Whether presence follows the game reader rather than a choice the player made.
    automatic: bool,
    /// What the socket was last asked to hold. Kept beside the link rather than read back off it:
    /// the link reports only what the server has confirmed, and that is `None` for the first
    /// moment of every connection.
    wanted: Option<warframe_status::Presence>,
}

impl PresenceHold {

    /// Whether presence tracks the game reader, and so has to be re-derived rather than only set
    /// when the player presses something.
    fn is_automatic(&self) -> bool {
        self.automatic
    }

    /// Move an automatic hold onto `derived`, which the caller read off the game reader. A no-op
    /// when the socket is already holding it, so a poll that changes nothing writes nothing.
    fn follow_reader(&mut self, derived: warframe_status::Presence) {
        if !self.automatic || self.wanted == Some(derived) {
            return;
        }
        self.wanted = Some(derived);
        if let Some(link) = &self.link {
            link.set(derived);
        }
    }


    /// What other players see, which is the server's answer rather than the request that was made.
    fn view(&self) -> app_core::PresenceView {
        app_core::PresenceView {
            status: self.link.as_ref().and_then(|link| link.committed()),
            wanted: self.wanted,
            auto: self.automatic,
        }
    }

}

/// Whether an inventory refresh may start, which is one question with two reasons to answer no:
/// another refresh is running, or one finished recently enough that repeating it would only cost
/// the player a process-memory read for the same answer.
///
/// Kept together because neither field means anything alone. `started` without `running` is a
/// debounce, and `running` without `started` is a refresh nothing will ever release.
#[derive(Clone, Default)]
struct RefreshIdle(Arc<(Mutex<bool>, std::sync::Condvar)>);

impl RefreshIdle {


    fn wait(&self) {
        let Ok(running) = self.0.0.lock() else {
            return;
        };
        drop(
            self.0
                .1
                .wait_while(running, |running| *running)
                .unwrap_or_else(|poisoned| poisoned.into_inner()),
        );
    }
}

#[derive(Default)]
struct RefreshWindow {
    /// When the last refresh began, held after it ends so the debounce outlives it.
    started: Option<Instant>,
    running: bool,
    idle: RefreshIdle,
}

impl RefreshWindow {


    fn idle_waiter(&self) -> RefreshIdle {
        self.idle.clone()
    }

}

struct Runtime {
    core: AppCore,
    app_data: PathBuf,
    setup_path: PathBuf,
    setup: SetupStatus,
    preferences: Preferences,
    preferences_path: PathBuf,
    transition: TransitionGate,
    refresh: RefreshWindow,
    monitor: MonitorLifecycle,
    game_running: bool,
    /// Last-known EE.log path, cached so reports can include it even after the game exits.
    last_ee_log_path: Option<PathBuf>,
    // Survives across missions on purpose: the same relic pools recur all evening, so a price
    // fetched two runs ago is one this run does not have to make. Shared with the collection, so
    // a pool warmed mid-mission also prices those items in the browser.
    live_prices: MarketPriceCache,
    presence: PresenceHold,
}

fn capability_authorized(
    setup: &SetupStatus,
    transition: &TransitionGate,
    permitted: impl FnOnce(AccessPolicy) -> bool,
) -> bool {
    !transition.is_active()
        && setup
            .access_mode
            .is_some_and(|mode| permitted(mode.policy()))
}

type SharedRuntime = Arc<Mutex<Runtime>>;

#[tauri::command]
async fn get_view(state: State<'_, SharedRuntime>) -> Result<AppView, String> {
    let shared = Arc::clone(state.inner());
    tauri::async_runtime::spawn_blocking(move || {
        let mut runtime = shared
            .lock()
            .map_err(|_| "application state is unavailable".to_owned())?;
        // The socket commits a status some milliseconds after it is asked to, on its own thread.
        // Reading it here means the switch settles on the next poll the frontend already makes,
        // rather than needing an event channel of its own for one field.
        publish_presence(&mut runtime)
    })
    .await
    .map_err(|_| "application view task failed".to_owned())?
}





/// ponytail: the game reader's own health, mapped straight across. `ready` means the process is
/// open, which is as much as this application currently knows. The upgrade is EE.log activity,
/// which is also what would let the `activity` object the API accepts be filled in.
fn auto_presence(runtime: &Runtime) -> warframe_status::Presence {
    let ready = runtime
        .core
        .current_view()
        .is_ok_and(|view| view.health().game_reader().state() == app_core::HealthState::Ready);
    if ready {
        warframe_status::Presence::Ingame
    } else {
        warframe_status::Presence::Online
    }
}

/// Copy what the socket says onto the view. Read rather than assumed: the switch shows what other
/// players see, which is the server's answer and not the request that was made.
///
/// Automatic mode is re-derived here rather than only when it is switched on. It maps the game
/// reader's state, and that state changes on its own. Computing it once at the press would mean
/// "follow the game" stopped following the moment Warframe was launched.
fn publish_presence(runtime: &mut Runtime) -> Result<AppView, String> {
    if runtime.presence.is_automatic() {
        let derived = auto_presence(runtime);
        runtime.presence.follow_reader(derived);
    }
    let presence = runtime.presence.view();
    runtime
        .core
        .set_presence(presence)
        .map_err(|_| "application view is unavailable".to_owned())
}

#[tauri::command]
async fn get_setup_status(state: State<'_, SharedRuntime>) -> Result<SetupStatus, String> {
    let shared = Arc::clone(state.inner());
    tauri::async_runtime::spawn_blocking(move || {
        let (stored, game_running) = {
            let runtime = shared
                .lock()
                .map_err(|_| "application state is unavailable".to_owned())?;
            (runtime.setup.clone(), runtime.game_running)
        };
        Ok(current_setup_status(stored, game_running))
    })
    .await
    .map_err(|_| "setup task failed".to_owned())?
}




fn restore_previous_runtime<F>(
    shared: &SharedRuntime,
    previous_setup: SetupStatus,
    mut lifecycle: MonitorLifecycle,
    persistence_restore: Result<(), String>,
    restart: F,
) -> Result<(), String>
where
    F: FnOnce(&mut MonitorLifecycle, AccessPolicy) -> Result<(), String>,
{
    let restart_result = previous_setup
        .access_mode
        .filter(|mode| mode.policy().starts_monitor())
        .map_or(Ok(()), |mode| restart(&mut lifecycle, mode.policy()));
    let effective_setup = if restart_result.is_ok() {
        previous_setup
    } else {
        // The durable previous selection may recover on the next launch. This process cannot
        // advertise Overlay or Full after failing to restore their required monitor.
        SetupStatus {
            setup_complete: true,
            access_mode: Some(AccessMode::Companion),
            ..SetupStatus::default()
        }
    };
    let mut runtime = shared
        .lock()
        .map_err(|_| "application state is unavailable".to_owned())?;
    // A fallback to Companion loses inventory access as surely as a chosen downgrade does.
    let installed = effective_setup
        .access_mode
        .map(AccessMode::policy)
        .unwrap_or_else(|| AccessMode::Companion.policy());
    apply_inventory_access(&mut runtime, &installed);
    runtime.setup = effective_setup;
    runtime.monitor = lifecycle;
    persistence_restore.and(restart_result)
}

fn begin_access_transition(
    runtime: &mut Runtime,
) -> Result<(MonitorTransitionGuard, SetupPersistenceSnapshot), String> {
    let guard = runtime.transition.begin()?;
    let persistence = SetupPersistenceSnapshot::capture(&runtime.setup_path)?;
    runtime.core.set_reads_inventory(false);
    Ok((guard, persistence))
}

fn transition_monitor(
    shared: &SharedRuntime,
    app: AppHandle,
    access_mode: AccessMode,
) -> Result<SetupStatus, String> {
    let policy = access_mode.policy();
    let (setup_path, persistence, previous_setup, mut lifecycle, refresh_idle, transition_guard) = {
        let mut runtime = shared
            .lock()
            .map_err(|_| "application state is unavailable".to_owned())?;
        if runtime.monitor.policy() == policy.starts_monitor().then_some(policy)
            && runtime.setup.access_mode == Some(access_mode)
        {
            return Ok(current_setup_status(
                runtime.setup.clone(),
                runtime.game_running,
            ));
        }
        let (transition_guard, persistence) = begin_access_transition(&mut runtime)?;
        let previous_setup = runtime.setup.clone();
        // The visible setup stays on the previous mode until the transition succeeds.
        // Observers polling get_setup_status keep seeing the effective mode (and the
        // frontend keeps its Pending review) while cleanup, persistence, and startup run;
        // authorization during the window is denied by the transition gate, not by this field.
        (
            runtime.setup_path.clone(),
            persistence,
            previous_setup,
            std::mem::take(&mut runtime.monitor),
            runtime.refresh.idle_waiter(),
            transition_guard,
        )
    };
    let _transition_guard = transition_guard;

    if let Err(error) = lifecycle.stop() {
        let rollback = restore_previous_runtime(
            shared,
            previous_setup,
            lifecycle,
            Ok(()),
            |lifecycle, policy| lifecycle.start(Arc::clone(shared), app.clone(), policy),
        );
        return Err(match rollback {
            Ok(()) => error,
            Err(rollback_error) => format!("{error}; rollback failed: {rollback_error}"),
        });
    }
    // `run_monitor` may already have handed a Full-mode refresh to a detached worker. Stopping
    // the monitor prevents another handoff; waiting here makes transition success the boundary
    // after which no process-memory acquisition from the old policy remains alive.
    refresh_idle.wait();
    let stored = match save_access_mode(&setup_path, access_mode) {
        Ok(stored) => stored,
        Err(error) => {
            let rollback = restore_previous_runtime(
                shared,
                previous_setup,
                lifecycle,
                persistence.restore(&setup_path),
                |lifecycle, policy| lifecycle.start(Arc::clone(shared), app, policy),
            );
            return Err(match rollback {
                Ok(()) => error,
                Err(rollback_error) => format!("{error}; rollback failed: {rollback_error}"),
            });
        }
    };

    if policy.starts_monitor()
        && let Err(error) = lifecycle.start(Arc::clone(shared), app.clone(), policy)
    {
        let rollback = restore_previous_runtime(
            shared,
            previous_setup,
            lifecycle,
            persistence.restore(&setup_path),
            |lifecycle, policy| lifecycle.start(Arc::clone(shared), app, policy),
        );
        return Err(match rollback {
            Ok(()) => error,
            Err(rollback_error) => format!("{error}; rollback failed: {rollback_error}"),
        });
    }

    let mut runtime = shared
        .lock()
        .map_err(|_| "application state is unavailable".to_owned())?;
    apply_inventory_access(&mut runtime, &policy);
    runtime.setup = stored.clone();
    runtime.monitor = lifecycle;
    Ok(current_setup_status(stored, runtime.game_running))
}

/// Tell the core whether the installed mode reads the inventory, and drop this run's inventory
/// facts once it cannot: they were read under the old mode's permission, and marks fall back to
/// what a saved collection proves. The collection's catalogue padding follows the same switch,
/// so a downgrade withdraws it as surely as it retires the facts.
fn apply_inventory_access(runtime: &mut Runtime, policy: &AccessPolicy) {
    runtime.core.set_reads_inventory(policy.acquire_inventory);
    if !policy.acquire_inventory {
        runtime.core.clear_mastery_facts();
    }
}

#[tauri::command]
async fn set_access_mode(
    app: AppHandle,
    state: State<'_, SharedRuntime>,
    access_mode: AccessMode,
) -> Result<SetupStatus, String> {
    let shared = Arc::clone(state.inner());
    let worker_shared = Arc::clone(&shared);
    let result = tauri::async_runtime::spawn_blocking(move || {
        transition_monitor(&worker_shared, app, access_mode)
    })
    .await
    .map_err(|_| "setup task failed".to_owned())?;
    if result.is_ok() && access_mode == AccessMode::Full {
        start_collection_prices(shared);
    }
    result
}

#[tauri::command]
async fn authorize_screen_capture(
    _app: AppHandle,
    state: State<'_, SharedRuntime>,
) -> Result<SetupStatus, String> {
    let capture_permitted = {
        let runtime = state
            .inner()
            .lock()
            .map_err(|_| "application state is unavailable".to_owned())?;
        capability_authorized(&runtime.setup, &runtime.transition, |policy| {
            policy.capture_screen
        })
    };
    if !capture_permitted {
        return Err("screen capture requires Overlay or Full access mode".to_owned());
    }

    #[cfg(not(target_os = "linux"))]
    {
        let _ = _app;
        Err("desktop capture is unavailable".to_owned())
    }

    #[cfg(target_os = "linux")]
    {
        tauri::async_runtime::spawn_blocking(reward_capture::portal::PortalCapture::authorize)
            .await
            .map_err(|_| "desktop capture task failed".to_owned())?
            .map_err(str::to_owned)?;
        // Portal authorization is an awaited system interaction. A downgrade can begin while the
        // chooser is open, so the permission checked before it is not authority to retain the
        // session afterward. Fail closed and retire the session the handshake just installed.
        let capture_still_permitted = {
            let runtime = state
                .inner()
                .lock()
                .map_err(|_| "application state is unavailable".to_owned())?;
            capability_authorized(&runtime.setup, &runtime.transition, |policy| {
                policy.capture_screen
            })
        };
        if !capture_still_permitted {
            let _ = reward_capture::portal::PortalCapture::close();
            return Err("screen capture requires Overlay or Full access mode".to_owned());
        }

        get_setup_status(state.clone()).await
    }
}

























fn initialize_runtime(app: &AppHandle) -> Result<SharedRuntime, Box<dyn std::error::Error>> {
    let app_data = app.path().app_data_dir()?;
    fs::create_dir_all(&app_data)?;
    let paths = resolve_local_paths(&app_data);
    let setup = read_setup_status(&paths.setup).map_err(std::io::Error::other)?;
    let mut core = AppCore::open(&paths.database)?;
    let live_prices = MarketPriceCache::new();
    core.set_live_prices(live_prices.clone());
    Ok(Arc::new(Mutex::new(Runtime {
        core,
        app_data,
        setup_path: paths.setup,
        setup,
        preferences: preferences::load_preferences(&paths.preferences),
        preferences_path: paths.preferences,
        refresh: RefreshWindow::default(),
        transition: TransitionGate::default(),
        monitor: MonitorLifecycle::default(),
        game_running: false,
        last_ee_log_path: None,
        live_prices,
        presence: PresenceHold::default(),
    })))
}

/// Price the collection: cached table first so items are priced before any request is made, then
/// at most one download for the day's dump. Nothing else. No request is made per item, ever,
/// unless the player asks for one.
///
/// There is nothing to schedule. The whole collection is priced by a single file, so this runs
/// once at start and is done: no queue, no worker, no rate limiting, because there are no
/// per-item requests to pace. A cached table that is already as new as anything published skips
/// the download entirely; the file is 3.9 MB and it changes once a day.
///
/// Relics used to be the exception, swept live at 3 requests a second for about 22 seconds of
/// every launch, because the dump's relic prices read up to 6x high. They are not an exception any
/// more: the fault was the *ask*, and the same file carries completed trades, which are per unit.
/// One file prices only the relics that traded that day, so `PriceTable::adopt` unions it with the
/// files before it and coverage goes from 45% of a real collection's relics to 96%. The sweep's
/// remaining job, the last few percent, is not worth 70 requests a launch against a holding
/// that came to 391p.
///
/// The dumps lag, so the usual launch re-downloads the same file it already had. The refreshed
/// table adopts from the table the runtime is *currently* serving, or the download would throw
/// away both the carried relic prices and every price the player spent a request on.
///
/// The download and the fold are deliberately separate steps. `latest_dump` spends seconds on the
/// network, so it runs outside the lock; the fold, the write to disk and the publish then happen
/// under one hold of it. Folding in a table read *before* the download would silently erase any
/// price a page refresh landed while it was in flight (prices the player has already paid
/// requests for), and erase them from disk as well as memory. Do not reorder these.
fn start_collection_prices(shared: SharedRuntime) {
    std::thread::spawn(move || {
        let Some(app_data) = shared.lock().ok().map(|runtime| runtime.app_data.clone()) else {
            return;
        };
        let now = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map(|elapsed| elapsed.as_secs())
            .unwrap_or_default();
        let cache = CollectionPriceCache::new(&app_data);
        let cached = cache.load_cached();
        if let Some(table) = cached.as_ref() {
            if let Ok(mut runtime) = shared.lock() {
                let priced = table.len();
                let date = table.dump_date().to_owned();
                runtime.core.set_collection_prices(Arc::new(table.clone()));
                let _ = runtime.core.record_collection_prices_ready(priced, date);
            }
        }
        if !cached
            .as_ref()
            .is_some_and(|table| dump_is_current(table.dump_date(), now))
        {
            let Some(source) = RelicsRunHttp::new() else {
                return;
            };
            // Seconds of network, outside the lock.
            let Ok(mut table) = latest_dump(&source, now) else {
                // A dump that could not be read and a disk that could not be written are different
                // problems with different fixes, and only one of them is warframe.market's.
                if let Ok(mut runtime) = shared.lock() {
                    let _ = runtime.core.record_collection_prices_degraded(
                        "No warframe.market price dump could be read",
                    );
                }
                return;
            };
            let Ok(mut runtime) = shared.lock() else {
                return;
            };
            // The current table, not `cached`: anything checked during the download is in here.
            if let Some(current) = runtime.core.collection_prices() {
                table.adopt(&current);
            }
            let stored = cache.store_table(&table);
            let priced = table.len();
            let date = table.dump_date().to_owned();
            runtime.core.set_collection_prices(Arc::new(table));
            let _ = match stored {
                Ok(()) => runtime.core.record_collection_prices_ready(priced, date),
                Err(_) => runtime.core.record_collection_prices_degraded(
                    "Prices loaded but could not be saved for the next start",
                ),
            };
        }
    });
}










#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    // Thread panics otherwise die in whatever terminal spawned the dev server; the log is
    // where a silent overlay gets diagnosed, so a panic anywhere is an error there too.
    {
        let default_hook = std::panic::take_hook();
        std::panic::set_hook(Box::new(move |info| {
            let thread = std::thread::current();
            log::error!(
                "[DEBUG-kiosk] panic in thread {}: {info}",
                thread.name().unwrap_or("<unnamed>")
            );
            default_hook(info);
        }));
    }
    // Run the whole app on X11, including under Wayland. The game is a Wine/Proton client and so is
    // always an X11 window, and X11 is the only display server that will tell a program where
    // another application's window is, or let it place a window above that application's fullscreen
    // surface. Wayland exposes neither by design: `wlr-layer-shell` covers the second half but is
    // absent on GNOME, and no protocol covers the first. Sharing the game's display server is what
    // makes the overlay land in the right place on every window manager rather than on some of them.
    //
    // Left alone if there is no X server to run on, so a session without one still gets the app
    // itself; only the overlay degrades.
    //
    // This puts the *main* window on XWayland too, which a compositor doing fractional
    // scaling will render blurry. Split the overlay into its own X11 process if that ever matters
    // more than having one.
    #[cfg(target_os = "linux")]
    if std::env::var_os("DISPLAY").is_some() {
        gtk::gdk::set_allowed_backends("x11");
    }
    let builder = tauri::Builder::default();
    builder
        // Raise the window that is already open rather than starting a rival process. Two instances
        // tail the same EE.log, write the same database and draw two override-redirect overlays at
        // the same coordinates over the game, where whichever raised last wins, so the strip on
        // screen need not be the build you just started.
        .plugin(tauri_plugin_single_instance::init(|app, _args, _cwd| {
            if let Some(window) = app.get_webview_window("main") {
                let _ = window.unminimize();
                let _ = window.show();
                let _ = window.set_focus();
            }
        }))
        // `reward-overlay` is only ever hidden, never destroyed, so Tauri still holds a live window
        // once the main window closes and the app stays up: tailing the log and drawing the overlay
        // over the game with no UI left to close it by.
        .on_window_event(|window, event| {
            if window.label() == "main"
                && matches!(event, tauri::WindowEvent::CloseRequested { .. })
            {
                window.app_handle().exit(0);
            }
        })
        .setup(|app| {
            // The file target keeps debug traces in dev builds and trims to Info in stable
            // releases: per-OCR-attempt debug lines land every 200 ms, and with only 5 MiB
            // per rotated file a stable session of hours would otherwise keep just the last
            // minutes of history, the very window the report block exists to serve.
            let file = tauri_plugin_log::Target::new(tauri_plugin_log::TargetKind::LogDir {
                file_name: Some("tennoscope.log".to_owned()),
            });
            let mut targets = vec![if cfg!(debug_assertions) {
                file
            } else {
                file.filter(|metadata| metadata.level() <= log::Level::Info)
            }];
            if cfg!(debug_assertions) {
                targets.push(tauri_plugin_log::Target::new(
                    tauri_plugin_log::TargetKind::Stdout,
                ));
            }
            app.handle().plugin(
                tauri_plugin_log::Builder::default()
                    // Debug for our own crates only: `wry`, `zbus` and `rustls` at Debug would
                    // evict the reward diagnostics from the rotation window this exists to hold.
                    //
                    // `app_lib` is the one that matters and the one that was missing: the log
                    // target is the *library* name from `[lib]`, not the package name, so naming
                    // only `tennoscope` filtered out every reward diagnostic there is:
                    // `[DEBUG-capture]`, `[DEBUG-card]` and `[DEBUG-poller]` all log from this
                    // crate's lib. The 2026-08-20 report is what that costs: a wall of identical
                    // `poll failed` warnings and no way to see which monitor was captured or what
                    // the cards actually read. `tennoscope` stays because the binary logs under it.
                    .level(log::LevelFilter::Info)
                    .level_for("app_lib", log::LevelFilter::Debug)
                    .level_for("tennoscope", log::LevelFilter::Debug)
                    .level_for("app_core", log::LevelFilter::Debug)
                    .level_for("warframe_acquisition", log::LevelFilter::Debug)
                    .level_for("warframe_market", log::LevelFilter::Debug)
                    .max_file_size(5 * 1024 * 1024)
                    .rotation_strategy(tauri_plugin_log::RotationStrategy::KeepSome(3))
                    .targets(targets)
                    .build(),
            )?;
            // Before anything can read a reward screen: the NSIS bundle ships Tesseract under the
            // resource directory so a Windows player installs one thing, not two.
            if let Ok(resources) = app.path().resource_dir() {
                reward_ocr::use_bundled_tesseract(&resources);
            }
            let runtime = initialize_runtime(app.handle())?;
            let startup = runtime
                .lock()
                .map(|state| current_setup_status(state.setup.clone(), state.game_running))
                .unwrap_or_default();
            app.manage(runtime);
            // The kiosk window's whole IPC surface: `get_kiosk_view` pulls whatever the poller
            if let Some(access_mode) = startup.access_mode {
                if access_mode == AccessMode::Full {
                    start_collection_prices(Arc::clone(app.state::<SharedRuntime>().inner()));
                }
                // The stored mode is installed here without a transition, so the switch a
                // transition would throw is thrown here.
                {
                    let mut runtime = app
                        .state::<SharedRuntime>()
                        .inner()
                        .lock()
                        .map_err(|_| "application state unavailable")?;
                    apply_inventory_access(&mut runtime, &access_mode.policy());
                }
                if access_mode.policy().starts_monitor() {
                    let shared = Arc::clone(app.state::<SharedRuntime>().inner());
                    let mut lifecycle = {
                        let mut runtime =
                            shared.lock().map_err(|_| "application state unavailable")?;
                        std::mem::take(&mut runtime.monitor)
                    };
                    lifecycle
                        .start(
                            Arc::clone(&shared),
                            app.handle().clone(),
                            access_mode.policy(),
                        )
                        .map_err(std::io::Error::other)?;
                    shared
                        .lock()
                        .map_err(|_| "application state unavailable")?
                        .monitor = lifecycle;
                }
            }
            // Always surface the status window after initialization.
            if let Some(window) = app.get_webview_window("main") {
                if let Err(error) = window.show() {
                    log::warn!("Could not show status window: {error}");
                }
                if let Err(error) = window.set_focus() {
                    log::debug!("Could not focus status window: {error}");
                }
            }
            Ok(())
        })
        .invoke_handler(tauri::generate_handler![
            get_view,
            get_setup_status,
            set_access_mode,
            authorize_screen_capture
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}

