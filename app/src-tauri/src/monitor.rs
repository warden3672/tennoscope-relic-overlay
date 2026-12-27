use super::{
    AccessPolicy, SharedRuntime, overlay_window, reward_capture,
    reward_log::{RewardLogEvent, RewardLogMachine},
    reward_observer::{RewardObservation, RewardObserverState},
    reward_ocr::{self, ScreenRewardSource},
    reward_recognition::{
        RecognitionTiming, RecognizedRewards, RewardPublication, RewardRecognition,
    },
};
use std::{
    collections::BTreeMap,
    fs,
    io::{Read, Seek, SeekFrom},
    path::{Path, PathBuf},
    sync::{
        Arc, Mutex,
        atomic::{AtomicU64, Ordering},
    },
    time::{Duration, Instant, SystemTime, UNIX_EPOCH},
};
use tauri::{AppHandle, Emitter, Manager};
#[cfg(target_os = "linux")]
use warframe_acquisition::LinuxProc as ProcessObserver;
#[cfg(windows)]
use warframe_acquisition::WindowsProc as ProcessObserver;
use warframe_acquisition::{
    AcquisitionError, CatalogCache, CatalogIndex, GameProcess, MarketPriceCache, ProcessDiscovery, RelicCatalogCache, RelicRewardIndex,
    RewardCatalogEntry, WarmOutcome, WfcdCatalogHttp, WfcdRelicCatalogHttp,
};
use warframe_acquisition::{CatalogFetch, CatalogLoadSource, RelicCatalogLoad, RelicCatalogSource};
use warframe_domain::RewardCandidate;

/// The live relic table source. It builds the HTTP client once per fetch so a failed client
/// build leaves the table in place instead of clearing it.
struct LiveRelicCatalogSource;

impl RelicCatalogSource for LiveRelicCatalogSource {
    fn fetch(&self) -> Result<Vec<u8>, CatalogFetch> {
        WfcdRelicCatalogHttp::new()?.fetch()
    }
}


const MARKER: &[u8] = b"Inventory sync done";
const CARRY_LIMIT: usize = 64;

pub(crate) struct LogObservation {
    identity: String,
    len: u64,
    bytes: Vec<u8>,
}
impl LogObservation {
    pub fn new(identity: impl Into<String>, len: u64, bytes: Vec<u8>) -> Self {
        Self {
            identity: identity.into(),
            len,
            bytes,
        }
    }
}

pub(crate) struct MonitorInput {
    now: u64,
    discovery: Result<Option<u32>, AcquisitionError>,
    launcher_seen: bool,
    log: Result<Option<LogObservation>, AcquisitionError>,
}
impl MonitorInput {
    pub fn running(now: u64, pid: u32, log: Option<LogObservation>) -> Self {
        Self {
            now,
            discovery: Ok(Some(pid)),
            launcher_seen: false,
            log: Ok(log),
        }
    }
    pub fn absent(now: u64, launcher_seen: bool) -> Self {
        Self {
            now,
            discovery: Ok(None),
            launcher_seen,
            log: Ok(None),
        }
    }
    pub fn error(now: u64, error: AcquisitionError) -> Self {
        Self {
            now,
            discovery: Err(error),
            launcher_seen: false,
            log: Ok(None),
        }
    }
    pub fn running_with_log_error(now: u64, pid: u32) -> Self {
        Self {
            now,
            discovery: Ok(Some(pid)),
            launcher_seen: false,
            log: Err(AcquisitionError::MemoryReadFailed { pid }),
        }
    }
}

#[derive(Debug, Eq, PartialEq)]
pub(crate) struct MonitorResult {
    pub refresh: bool,
    pub acquisition_health: Option<AcquisitionError>,
    pub log_health: Option<LogMonitorDiagnostic>,
}

pub(crate) struct MonitorMachine {
    cooldown: u64,
    process: Option<u32>,
    attached_since: Option<u64>,
    last_refresh: Option<u64>,
    pending: bool,
    log_identity: Option<String>,
    log_offset: u64,
    carry: Vec<u8>,
}

impl MonitorMachine {
    pub fn new(cooldown_seconds: u64) -> Self {
        Self {
            cooldown: cooldown_seconds,
            process: None,
            attached_since: None,
            last_refresh: None,
            pending: false,
            log_identity: None,
            log_offset: 0,
            carry: Vec::new(),
        }
    }

    pub const fn log_offset(&self) -> u64 {
        self.log_offset
    }
    pub const fn process_pid(&self) -> Option<u32> {
        self.process
    }
    pub fn log_identity(&self) -> Option<&str> {
        self.log_identity.as_deref()
    }
    pub fn attached_since(&self) -> Option<u64> {
        self.attached_since
    }

    pub fn tick(&mut self, input: MonitorInput) -> MonitorResult {
        let pid = match input.discovery {
            Ok(Some(pid)) => pid,
            Ok(None) => {
                if self.process.is_some() {
                    log::info!("monitor: game process gone, resetting");
                }
                self.reset_process();
                let acquisition_health = if input.launcher_seen {
                    AcquisitionError::LauncherRunning
                } else {
                    AcquisitionError::GameNotRunning
                };
                return MonitorResult {
                    refresh: false,
                    acquisition_health: Some(acquisition_health),
                    log_health: Some(LogMonitorDiagnostic::Unavailable),
                };
            }
            Err(error) => {
                return MonitorResult {
                    refresh: false,
                    acquisition_health: Some(error),
                    log_health: Some(LogMonitorDiagnostic::Unavailable),
                };
            }
        };
        let mut event = false;
        if self.process != Some(pid) {
            self.reset_process();
            self.process = Some(pid);
            self.attached_since = Some(input.now);
            event = true;
        }
        match input.log {
            Err(error) => {
                log::warn!("monitor: EE.log read failed: {error}");
                MonitorResult {
                    refresh: self.schedule(input.now, event),
                    acquisition_health: None,
                    log_health: Some(LogMonitorDiagnostic::ReadFailed),
                }
            }
            Ok(Some(log)) => {
                event |= self.ingest(log);
                MonitorResult {
                    refresh: self.schedule(input.now, event),
                    acquisition_health: None,
                    log_health: Some(LogMonitorDiagnostic::Ready),
                }
            }
            Ok(None) => MonitorResult {
                refresh: self.schedule(input.now, event),
                acquisition_health: None,
                log_health: Some(LogMonitorDiagnostic::Unavailable),
            },
        }
    }

    fn schedule(&mut self, now: u64, event: bool) -> bool {
        self.pending |= event;
        let ready = self
            .last_refresh
            .is_none_or(|last| now.saturating_sub(last) >= self.cooldown);
        if self.pending && ready {
            self.pending = false;
            self.last_refresh = Some(now);
            true
        } else {
            false
        }
    }

    fn ingest(&mut self, log: LogObservation) -> bool {
        let rotated =
            self.log_identity.as_deref() != Some(&log.identity) || log.len < self.log_offset;
        if rotated {
            log::info!("monitor: EE.log rotated or changed identity");
            self.log_identity = Some(log.identity);
            self.log_offset = 0;
            self.carry.clear();
        }
        if self.log_offset == 0 && log.bytes.is_empty() {
            self.log_offset = log.len;
            return false;
        }
        let mut joined = std::mem::take(&mut self.carry);
        joined.extend_from_slice(&log.bytes);
        let mut triggered = false;
        let mut line_start = 0;
        for (index, byte) in joined.iter().enumerate() {
            if *byte == b'\n' {
                triggered |= joined[line_start..index]
                    .windows(MARKER.len())
                    .any(|window| window == MARKER);
                line_start = index + 1;
            }
        }
        self.carry.extend_from_slice(&joined[line_start..]);
        if self.carry.len() > CARRY_LIMIT {
            self.carry.drain(..self.carry.len() - CARRY_LIMIT);
        }
        self.log_offset = log.len;
        triggered
    }

    fn reset_process(&mut self) {
        self.process = None;
        self.attached_since = None;
        self.log_identity = None;
        self.log_offset = 0;
        self.carry.clear();
        self.pending = false;
    }
}
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub(crate) enum LogMonitorDiagnostic {
    Ready,
    Unavailable,
    ReadFailed,
}

/// Unix seconds of the session a chunk of EE.log belongs to, taken from the `[UTC: ...]` clock the
/// game writes near the top of every log. EE.log lines themselves carry only engine uptime, so
/// this line is the only place a log says when it happened.
pub(crate) fn ee_log_session_start_utc(bytes: &[u8]) -> Option<u64> {
    let start = find_subslice(bytes, b"[UTC: ")? + b"[UTC: ".len();
    let end = start + find_subslice(&bytes[start..], b"]")?;
    let clock = std::str::from_utf8(&bytes[start..end]).ok()?;
    civil_from_clock(clock)
}

fn find_subslice(haystack: &[u8], needle: &[u8]) -> Option<usize> {
    haystack
        .windows(needle.len())
        .position(|window| window == needle)
}

/// `Sat Aug 22 02:01:50 2026` as seconds since the epoch. The weekday is parsed past rather than
/// checked: the date carries it, and a mismatch is the game's problem to lie about, not ours.
fn civil_from_clock(clock: &str) -> Option<u64> {
    const MONTHS: [&str; 12] = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];
    let mut fields = clock.split_whitespace();
    fields.next()?;
    let month_name = fields.next()?;
    let month = MONTHS.iter().position(|name| *name == month_name)? as u32 + 1;
    let day = fields.next()?.parse::<u32>().ok()?;
    let mut time = fields.next()?.split(':');
    let hour = time.next()?.parse::<u32>().ok()?;
    let minute = time.next()?.parse::<u32>().ok()?;
    let second = time.next()?.parse::<u32>().ok()?;
    let year = fields.next()?.parse::<i64>().ok()?;
    if !(1..=31).contains(&day) || hour > 23 || minute > 59 || second > 59 {
        return None;
    }
    Some(
        (days_from_civil(year, month, day) * 86_400
            + hour as i64 * 3_600
            + minute as i64 * 60
            + second as i64) as u64,
    )
}

/// Days from 1970-01-01, civil algorithm (Hinnant): months are counted from March so a leap day
/// rides at the end of the year instead of splitting February.
fn days_from_civil(year: i64, month: u32, day: u32) -> i64 {
    let year = if month <= 2 { year - 1 } else { year };
    let era = if year >= 0 { year } else { year - 399 } / 400;
    let year_of_era = year - era * 400;
    let month_from_march = (month as i64 + 9) % 12;
    let day_of_year = (153 * month_from_march + 2) / 5 + day as i64 - 1;
    let day_of_era = year_of_era * 365 + year_of_era / 4 - year_of_era / 100 + day_of_year;
    era * 146_097 + day_of_era - 719_468
}

/// Byte offset of the first line at or after `floor` on the log's wall clock, or `None` when every
/// line is older. A line's wall time is the session start plus its leading uptime; a line without
/// one (the game drops it on a few shutdown lines) rides the uptime of the line above.
pub(crate) fn ee_log_stale_prefix_end(bytes: &[u8], session_start: u64, floor: u64) -> Option<usize> {
    let floor = floor as f64;
    let session_start = session_start as f64;
    let mut uptime = 0.0_f64;
    let fresh = |line: &[u8], uptime: &mut f64| -> bool {
        if let Some(parsed) = leading_uptime(line) {
            *uptime = parsed;
        }
        session_start + *uptime >= floor
    };
    let mut line_start = 0;
    for (index, byte) in bytes.iter().enumerate() {
        if *byte == b'\n' {
            if fresh(&bytes[line_start..index], &mut uptime) {
                return Some(line_start);
            }
            line_start = index + 1;
        }
    }
    if line_start < bytes.len() && fresh(&bytes[line_start..], &mut uptime) {
        return Some(line_start);
    }
    None
}

/// The engine uptime a line opens with, when it opens with one at all.
fn leading_uptime(line: &[u8]) -> Option<f64> {
    let end = line
        .iter()
        .position(|byte| *byte == b' ' || *byte == b'\t')
        .unwrap_or(line.len());
    let uptime = std::str::from_utf8(&line[..end])
        .ok()?
        .parse::<f64>()
        .ok()?;
    uptime.is_finite().then_some(uptime)
}

/// How far before attachment a line may still have happened and count as fresh. EE.log reaches
/// this process seconds after the events it describes, measured at ~7.5s on 2026-07-27, so a
/// line written just after attach can carry a timestamp from just before it.
pub(crate) const EE_LOG_ATTACH_GRACE_SECS: u64 = 60;

/// Where a from-zero read of a replacement EE.log may start, given the moment the monitor attached
/// to the game process it is reading for. `None` means the whole file predates the session and
/// none of it may be replayed.
///
/// 2026-08-22 is why this exists. The EE.log path resolution flipped between Wine prefixes a
/// second after attach, the flip reset the read offset to zero, and the morning's fissure replayed
/// as if it were live: the poller armed from eleven-hour-old relic loads, the reward pipeline ran
/// against a screen that did not exist, and health ended the day degraded for a game that was
/// never running. A file that cannot be placed in time at all is treated as stale: a missed
/// reward is quieter than a false report.
pub(crate) fn ee_log_rotation_keep_from(
    bytes: &[u8],
    file_created_unix: Option<u64>,
    attached_since: Option<u64>,
) -> Option<usize> {
    let Some(attached) = attached_since else {
        return Some(0);
    };
    let floor = attached.saturating_sub(EE_LOG_ATTACH_GRACE_SECS);
    if let Some(session_start) = ee_log_session_start_utc(bytes) {
        return ee_log_stale_prefix_end(bytes, session_start, floor);
    }
    if file_created_unix.is_some_and(|created| created >= floor) {
        return Some(0);
    }
    None
}
#[cfg(unix)]
pub(crate) fn inventory_log_path(pid: u32) -> Option<PathBuf> {
    inventory_log_path_at(Path::new("/proc"), pid)
}

/// On Windows the game writes to its own `%LOCALAPPDATA%`, so there is no prefix to discover and
/// the PID is not needed, but the signature is shared with the Wine path, which does need it.
#[cfg(windows)]
pub(crate) fn inventory_log_path(_pid: u32) -> Option<PathBuf> {
    inventory_log_under(Path::new(&std::env::var_os("LOCALAPPDATA")?))
}

/// The log under a given `%LOCALAPPDATA%`, if the game has written one.
///
/// Taking the root as an argument is what makes the layout testable against a synthetic tree; the
/// Wine path is parameterised the same way and for the same reason.
#[cfg(windows)]
pub(crate) fn inventory_log_under(local_appdata: &Path) -> Option<PathBuf> {
    let path = local_appdata.join("Warframe/EE.log");
    // `is_file` and not `exists`: an uninstall can leave the folder behind, and taking a directory
    // for the log turns every later read into a permission error instead of "the game has not run".
    path.is_file().then_some(path)
}

#[cfg(unix)]
pub(crate) fn inventory_log_path_at(proc_root: &Path, pid: u32) -> Option<PathBuf> {
    let mut prefixes = Vec::new();
    let process_root = proc_root.join(pid.to_string());
    if let Ok(environment) = fs::read(process_root.join("environ")) {
        if let Some(prefix) = environment
            .split(|byte| *byte == 0)
            .find_map(|entry| entry.strip_prefix(b"WINEPREFIX="))
            .and_then(|value| String::from_utf8(value.to_vec()).ok())
        {
            prefixes.push(PathBuf::from(prefix));
        }
    }
    for source in [
        fs::read_link(process_root.join("exe"))
            .ok()
            .map(|path| path.to_string_lossy().into_owned()),
        fs::read_to_string(process_root.join("maps")).ok(),
    ]
    .into_iter()
    .flatten()
    {
        for line in source.lines() {
            let Some(path_start) = line.find('/') else {
                continue;
            };
            if let Some((prefix, _)) = line[path_start..].rsplit_once("/drive_c/") {
                prefixes.push(PathBuf::from(prefix));
            }
        }
    }
    prefixes.sort();
    prefixes.dedup();
    for prefix in prefixes {
        let users = prefix.join("drive_c/users");
        let Ok(users) = fs::read_dir(users) else {
            continue;
        };
        for user in users.flatten() {
            for relative in [
                "AppData/Local/Warframe/EE.log",
                "Local Settings/Application Data/Warframe/EE.log",
            ] {
                let path = user.path().join(relative);
                if path.is_file() {
                    return Some(path);
                }
            }
        }
    }
    None
}

#[cfg(target_os = "linux")]
fn should_close_portal(previous: Option<u32>, current: Option<u32>) -> bool {
    previous.is_some() && current.is_none()
}

fn process_was_replaced(previous: Option<u32>, current: Option<u32>) -> bool {
    matches!((previous, current), (Some(previous), Some(current)) if previous != current)
}

fn confirmed_process_observation<T: Copy, E>(
    discovered: &Result<Option<T>, E>,
) -> Option<Option<T>> {
    discovered.as_ref().ok().copied()
}



/// The access policy and monitor generation for this event.
#[derive(Clone, Copy)]
struct EventScope<'a> {
    policy: AccessPolicy,
    generation: &'a MonitorGeneration,
}

/// What the overlay should do with one drained recognition update.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
enum Visibility {
    /// Show the strip for this many cards.
    Draw(usize),
    Hide,
}

/// Recognition delivers a Gone before any recovered cards. A diagnostic on its own
/// does not change the last confirmed strip.
fn plan_presentation(
    cards: Option<Vec<RewardObservation>>,
    gone: bool,
    observer: &mut RewardObserverState,
) -> Option<Visibility> {
    if let Some(cards) = cards {
        let transition = observer.observe(cards);
        return transition
            .show
            .then_some(Visibility::Draw(transition.choices.len()));
    }
    if gone {
        let transition = observer.miss();
        return transition.hide.then_some(Visibility::Hide);
    }
    None
}

/// Everything whose lifetime is one monitored Warframe process's reward stream.
///
/// The monitor supplies events and application side effects; this session owns the coupled
/// observation, responder-scan and recognition state that must turn over together.
/// Recognition owns the catalog-derived relic pool, background OCR, acceptance and
/// stale-result retirement. The monitor never captures synchronously.
struct RewardSession {
    recognition: RewardRecognition<ScreenRewardSource, fn() -> ScreenRewardSource>,
    observer: RewardObserverState,
    price_cache: MarketPriceCache,
    /// Consecutive background failures and their reason, so routine pre-screen blanks do not
    /// mark health degraded every poll while broken capture still reports immediately.
    degraded_reason: Option<String>,
    degraded_streak: u32,
}

impl RewardSession {
    fn new(
        catalog: Option<CatalogIndex>,
        relics: Option<RelicRewardIndex>,
        rewards: Vec<RewardCatalogEntry>,
        price_cache: MarketPriceCache,
    ) -> Self {
        Self {
            recognition: RewardRecognition::new(
                catalog,
                relics,
                rewards,
                RecognitionTiming::live(),
                ScreenRewardSource::new,
            ),
            observer: RewardObserverState::new(1, 1),
            price_cache,
            degraded_reason: None,
            degraded_streak: 0,
        }
    }

    fn handle_event(
        &mut self,
        event: RewardLogEvent,
        process: Option<GameProcess>,
        procfs: &ProcessObserver,
        shared: &SharedRuntime,
        app: &AppHandle,
        scope: EventScope<'_>,
    ) {
        match event {
            
            
            
            RewardLogEvent::ResponsesComplete { .. } => {
                // Constraints for the background reader; never captures here.
                // A vanished game has no window to read, so skip stale rosters.
                if process.is_some() {
                    self.recognition.observe(&event);
                }
            }
            RewardLogEvent::BaselineRequested { .. } => {
                let Some(_process) = process else {
                    self.recognition.close();
                    return;
                };
                self.recognition.observe(&event);
                // Price the pool while the mission is still running; the reward screen is
                // minutes away. Warming never blocks event handling.
                let entries = self.recognition.pool_entries();
                spawn_market_price_warm(&entries, &self.price_cache);
            }
            RewardLogEvent::ChoicesReady { .. } => {
                if process.is_none() {
                    return;
                }
                self.recognition.observe(&event);
            }
            RewardLogEvent::Closed => self.close(shared, app),
            _ => {}
        }
    }

    

    fn publish(
        &mut self,
        recognized: RecognizedRewards,
        shared: &SharedRuntime,
        app: &AppHandle,
        now: u64,
        generation: &MonitorGeneration,
    ) -> Option<Vec<RewardObservation>> {
        let publication = recognized.publication;
        let cards = recognized.cards;
        let elapsed = recognized.elapsed;
        let ran = publication.publish(|| {
            apply_reward_observations(shared, self.recognition.rewards(), &cards, &BTreeMap::new());
            let _ = app.emit_to("reward-overlay", "reward-updated", ());
            spawn_market_price_fetch(
                &cards,
                shared,
                app,
                self.recognition.rewards(),
                &self.price_cache,
                now,
                generation,
                publication.clone(),
            );
            if let Ok(mut runtime) = shared.lock() {
                let _ = runtime.core.record_capture_source_ready(
                    "ocr",
                    elapsed.as_millis(),
                    now.to_string(),
                );
            }
        });
        ran.then_some(cards)
    }

    /// Only a published set may request a native show or resize.
    fn present(
        &mut self,
        shared: &SharedRuntime,
        app: &AppHandle,
        cards: Option<Vec<RewardObservation>>,
        gone: bool,
    ) {
        match plan_presentation(cards, gone, &mut self.observer) {
            Some(Visibility::Draw(count)) => {
                let notice = overlay_window::show_reward_overlay(app, count);
                // Read the cards but could not find the window to draw over: on Windows that is
                // exclusive fullscreen, and the player is the only one who can fix it.
                if let Some(notice) = notice
                    && let Ok(mut runtime) = shared.lock()
                {
                    let _ = runtime.core.record_capture_degraded(notice);
                }
            }
            Some(Visibility::Hide) => overlay_window::hide_reward_overlay(app),
            None => {}
        }
    }

    fn drain_recognition(
        &mut self,
        shared: &SharedRuntime,
        app: &AppHandle,
        now: u64,
        generation: &MonitorGeneration,
    ) {
        // The monitor never captures here; it only drains what the background reader found.
        // A slow capture therefore cannot delay overlay hide, game-gone or the next event.
        let update = self.recognition.poll();
        let had_recognized = update.recognized.is_some();
        // Only cards the gate actually published may drive a show: a delivery it declined is
        // not what the overlay should display.
        let published = update
            .recognized
            .and_then(|recognized| self.publish(recognized, shared, app, now, generation));
        self.present(shared, app, published, update.hide);
        if let Some(failure) = update.failure {
            let (reason, streak) = if self.degraded_reason.as_deref() == Some(&failure.reason) {
                self.degraded_streak = self.degraded_streak.saturating_add(1);
                (
                    self.degraded_reason.clone().unwrap_or_default(),
                    self.degraded_streak,
                )
            } else {
                self.degraded_reason = Some(failure.reason.clone());
                self.degraded_streak = 1;
                (failure.reason.clone(), 1)
            };
            // Routine pre-screen blanks only matter after a sustained streak; broken capture
            // reports immediately. Without this gate a baseline set minutes before the screen
            // would mark health degraded every poll while nothing is expected on screen.
            if crate::reward_recognition::poll_failure_is_worth_warning(&reason, streak)
                && let Ok(mut runtime) = shared.lock()
            {
                let _ = runtime
                    .core
                    .record_capture_degraded(format!("Screen capture failed: {reason}"));
            }
        } else if had_recognized || update.hide {
            self.degraded_reason = None;
            self.degraded_streak = 0;
        }
    }

    fn game_gone(&mut self, app: &AppHandle) {
        // Suspend without clearing the pool: a transient process-absent tick must not blind the
        // fissure, since relic baselines are one-shot log lines with no recovery path. The worker
        // drops its source and pauses; recognition resumes against the preserved pool when the
        // process returns. Full clearing is reserved for the log's Closed event.
        self.recognition.suspend();
        if self.observer.miss().hide {
            overlay_window::hide_reward_overlay(app);
        }
    }

    fn resume(&mut self) {
        self.recognition.resume();
    }

    fn close(&mut self, shared: &SharedRuntime, app: &AppHandle) {
        self.recognition.close();
        self.observer.miss();
        // A new screen starts a fresh degraded-health streak; otherwise the next fissure's
        // first routine blank could hit the warning threshold on the previous screen's count.
        self.degraded_reason = None;
        self.degraded_streak = 0;
        overlay_window::hide_reward_overlay(app);
        if let Ok(mut runtime) = shared.lock() {
            let _ = runtime.core.apply_reward_candidates(Vec::new());
        }
    }
}

pub(crate) fn run(
    shared: SharedRuntime,
    app: AppHandle,
    policy: AccessPolicy,
    generation: MonitorGeneration,
) {
    debug_assert!(policy.observe_process_presence);
    let procfs = ProcessObserver::new();
    let mut machine = MonitorMachine::new(15);
    let mut reward_log = RewardLogMachine::default();
    let mut announced_process = None;
    let mut tracked_resolution: Option<(u32, Option<PathBuf>)> = None;
    // Survives across missions on purpose: the same relic pools recur all evening, so a price
    // fetched two runs ago is one this run does not have to make.
    let price_cache = shared
        .lock()
        .map(|runtime| runtime.live_prices.clone())
        .unwrap_or_default();
    let catalog = shared
        .lock()
        .ok()
        .and_then(|runtime| load_catalog(&runtime.app_data));
    let reward_catalog = catalog
        .as_ref()
        .map(CatalogIndex::reward_entries)
        .unwrap_or_default();
    let unix_now = || {
        SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap_or_default()
            .as_secs()
    };
    let cache = shared
        .lock()
        .ok()
        .map(|runtime| RelicCatalogCache::new(runtime.app_data.join("catalog")));
    let (mut relic_refresh, relic_catalog) = RelicTableRefresh::open(cache, unix_now());
    let mut reward_session =
        RewardSession::new(catalog, relic_catalog, reward_catalog, price_cache.clone());
    // EE.log reaches us seconds after the events it describes (measured at ~7.5s on 2026-07-27),
    // by which time the fifteen-second reward screen can already be gone. The relic-load signal
    // arrives minutes ahead of the screen though, so it can arm a poller that watches for the cards
    // directly. The closed-set match is its own detector: only the reward screen yields four names
    // from this squad's relic pool.

    while generation.is_current() {
        let now = unix_now();
        let discovered = procfs.discover();
        let confirmed_process = confirmed_process_observation(&discovered);
        #[cfg(target_os = "linux")]
        let mut close_portal = false;
        if let Some(process) = confirmed_process {
            if process != announced_process {
                #[cfg(target_os = "linux")]
                {
                    close_portal = should_close_portal(
                        announced_process.map(|process: GameProcess| process.pid()),
                        process.map(|process| process.pid()),
                    );
                }
                if let Ok(mut runtime) = shared.lock() {
                    runtime.game_running = process.is_some();
                    if process.is_some() {
                        let _ = runtime.core.record_game_process_ready();
                    }
                }
                announced_process = process;
            }
        }
        // A discovery error is not evidence that Warframe exited. Keep the last confirmed process
        // for reward teardown and event handling until procfs reports an actual absence.
        let process = confirmed_process.unwrap_or(announced_process);
        if process_was_replaced(
            tracked_resolution.as_ref().map(|(pid, _)| *pid),
            process.map(|game| game.pid()),
        ) {
            reward_session.close(&shared, &app);
            reward_log = RewardLogMachine::default();
        }
        let (input, log_bytes) = match discovered {
            Ok(None) => (
                MonitorInput::absent(now, procfs.launcher_present()),
                Vec::new(),
            ),
            Err(error) => (MonitorInput::error(now, error), Vec::new()),
            Ok(Some(process)) => {
                let path = inventory_log_path(process.pid());
                if monitor_path_changed(tracked_resolution.as_ref(), process.pid(), path.as_deref())
                {
                    log::debug!(
                        "monitor: EE.log path resolution pid={} found={}",
                        process.pid(),
                        path.is_some()
                    );
                    tracked_resolution = Some((process.pid(), path.clone()));
                    if let Some(ref ee_path) = path {
                        if let Ok(mut runtime) = shared.lock() {
                            runtime.last_ee_log_path = Some(ee_path.clone());
                        }
                    }
                }
                build_monitor_input(&machine, now, process.pid(), path)
            }
        };
        let result = machine.tick(input);
        
        
        if let Some(log_health) = result.log_health {
            if let Ok(mut runtime) = shared.lock() {
                let _ = match log_health {
                    LogMonitorDiagnostic::Ready => runtime.core.record_log_monitor_ready(),
                    LogMonitorDiagnostic::Unavailable => {
                        runtime.core.record_log_monitor_idle("Waiting for Warframe")
                    }
                    LogMonitorDiagnostic::ReadFailed => runtime
                        .core
                        .record_log_monitor_failure("EE.log could not be read"),
                };
            }
        }
        for event in reward_log.observe_bytes(&log_bytes) {
            if generation.is_current() {
                reward_session.handle_event(
                    event,
                    process,
                    &procfs,
                    &shared,
                    &app,
                    EventScope {
                        policy,
                        generation: &generation,
                    },
                );
            }
        }
        if process.is_none() {
            reward_session.game_gone(&app);
            reward_ocr::clear_latest_matched_rect();
            #[cfg(target_os = "linux")]
            if close_portal && let Err(reason) = reward_capture::portal::PortalCapture::close() {
                log::warn!(
                    "[DEBUG-capture] could not close the screencast session ({reason}); \
                     the screen-sharing indicator may stay lit until this process exits"
                );
            }
        } else {
            // A returning process resumes recognition against the preserved pool; suspend
            // made the absence idempotent, so this is a no-op while already active.
            reward_session.resume();
        }
        if let Some(table) = relic_refresh.poll(now, Instant::now(), LiveRelicCatalogSource) {
            reward_session.recognition.replace_relic_table(table);
        }
        if process.is_some() {
            reward_session.drain_recognition(&shared, &app, now, &generation);
        }
        let poll_interval = if reward_log.reward_window_open() {
            Duration::from_millis(10)
        } else {
            Duration::from_millis(100)
        };
        std::thread::park_timeout(poll_interval);
    }
    reward_session.close(&shared, &app);
    reward_ocr::clear_latest_matched_rect();
    #[cfg(target_os = "linux")]
    let _ = reward_capture::portal::PortalCapture::close();
    if let Ok(mut runtime) = shared.lock() {
        runtime.game_running = false;
    }
}


fn load_catalog(app_data: &Path) -> Option<CatalogIndex> {
    let cache = CatalogCache::new(app_data.join("catalog"));
    if let Ok(catalog) = cache.load_cached() {
        return Some(catalog.index().clone());
    }
    let source = WfcdCatalogHttp::new().ok()?;
    let now = SystemTime::now().duration_since(UNIX_EPOCH).ok()?.as_secs();
    cache
        .load(&source, now)
        .ok()
        .map(|catalog| catalog.index().clone())
}

const RELIC_REFRESH_RETRY: Duration = Duration::from_secs(5 * 60);

struct RelicTableRefresh {
    cache: Option<Arc<RelicCatalogCache>>,
    fresh_at: Option<u64>,
    retry_after: Option<Instant>,
    pending: Option<std::thread::JoinHandle<Option<RelicCatalogLoad>>>,
}

impl RelicTableRefresh {
    fn open(cache: Option<RelicCatalogCache>, now: u64) -> (Self, Option<RelicRewardIndex>) {
        let cached = cache.as_ref().and_then(|cache| cache.load_cached(now).ok());
        let fresh_at = cached
            .as_ref()
            .filter(|load| load.source() == CatalogLoadSource::FreshCache)
            .map(RelicCatalogLoad::fetched_unix);
        let table = cached.map(|load| Self::take_index(load, now));
        (
            Self {
                cache: cache.map(Arc::new),
                fresh_at,
                retry_after: None,
                pending: None,
            },
            table,
        )
    }

    fn poll(
        &mut self,
        now: u64,
        tick: Instant,
        source: impl RelicCatalogSource + Send + 'static,
    ) -> Option<RelicRewardIndex> {
        if self.pending.as_ref().is_some_and(|job| !job.is_finished()) {
            return None;
        }
        if let Some(worker) = self.pending.take() {
            if let Some(load) = worker.join().ok().flatten() {
                self.fresh_at = Some(load.fetched_unix());
                self.retry_after = None;
                return Some(Self::take_index(load, now));
            }
            self.retry_after = Some(tick + RELIC_REFRESH_RETRY);
            return None;
        }
        if self.retry_after.is_some_and(|deadline| tick < deadline)
            || self
                .fresh_at
                .and_then(|stamp| now.checked_sub(stamp))
                .is_some_and(|age| age < warframe_acquisition::RELIC_CATALOG_MAX_AGE_SECS)
        {
            return None;
        }
        let cache = Arc::clone(self.cache.as_ref()?);
        self.pending = Some(std::thread::spawn(move || cache.refresh(&source, now).ok()));
        None
    }

    fn take_index(load: RelicCatalogLoad, now: u64) -> RelicRewardIndex {
        log::info!(
            "relic catalog: source={:?} fetched={} age_s={} relics={} reward_rows={}",
            load.source(),
            load.fetched_unix(),
            load.age_secs(now),
            load.index().relic_count(),
            load.index().reward_names().count(),
        );
        load.into_index()
    }
}







/// Fetch platinum prices without blocking the overlay.
///
/// Ducats cannot rank relic rewards on their own, since most commons share a value; platinum is
/// what separates them. But the cards matter more than their prices, and the reward screen only
/// lives for fifteen seconds, so the overlay goes up first and the prices land when they land. The
/// cards render an em dash until then.
#[allow(clippy::too_many_arguments)]
fn spawn_market_price_fetch(
    choices: &[RewardObservation],
    shared: &SharedRuntime,
    app: &AppHandle,
    reward_catalog: &[RewardCatalogEntry],
    price_cache: &MarketPriceCache,
    now: u64,
    generation: &MonitorGeneration,
    publication: RewardPublication,
) {
    let names = choices.to_vec();
    let price_cache = price_cache.clone();
    let app = app.clone();
    spawn_market_price_worker(
        names,
        Arc::clone(shared),
        reward_catalog.to_vec(),
        now,
        generation.clone(),
        publication,
        move |choices| {
            // Anything the pool warmed while the mission was still running is already here, so the
            // common case does no requests at all and the overlay never shows a dash. Only a reward
            // the warm pass missed (a pool that never loaded, an API that was down then) is
            // fetched now, and it is fetched with no gap because the screen is already up.
            let mut prices = choices
                .iter()
                .filter_map(|choice| Some((choice.name.clone(), price_cache.get(&choice.name)?)))
                .collect::<BTreeMap<_, _>>();
            let missing = choices
                .iter()
                .filter(|choice| !prices.contains_key(&choice.name))
                .map(|choice| choice.name.clone())
                .collect::<Vec<_>>();
            let mut outcome = WarmOutcome::default();
            if !missing.is_empty()
                && let Some(market) = warframe_acquisition::WarframeMarketHttp::new()
            {
                outcome = price_cache.warm(&market, &missing, Duration::ZERO);
                for name in missing {
                    if let Some(price) = price_cache.get(&name) {
                        prices.insert(name, price);
                    }
                }
            }
            // An oversize response is worth saying even when the cache carried the screen, because
            // it stops every future price and nothing else would report it. An empty screen with no
            // failure to name means no request was made at all.
            let failure = outcome.failure().or_else(|| {
                prices
                    .is_empty()
                    .then_some("warframe.market pricing is unavailable for these rewards")
            });
            (prices, failure)
        },
        move || {
            let _ = app.emit_to("reward-overlay", "reward-updated", ());
        },
    );
}

#[allow(clippy::too_many_arguments)]
fn spawn_market_price_worker<Fetch, Emit>(
    choices: Vec<RewardObservation>,
    shared: SharedRuntime,
    reward_catalog: Vec<RewardCatalogEntry>,
    now: u64,
    generation: MonitorGeneration,
    publication: RewardPublication,
    fetch: Fetch,
    emit: Emit,
) -> std::thread::JoinHandle<()>
where
    Fetch: FnOnce(&[RewardObservation]) -> (BTreeMap<String, u32>, Option<&'static str>)
        + Send
        + 'static,
    Emit: FnOnce() + Send + 'static,
{
    std::thread::spawn(move || {
        let (prices, failure) = fetch(&choices);
        generation.publish(|| {
            publication.if_current(|| {
                if let Some(failure) = failure
                    && let Ok(mut runtime) = shared.lock()
                {
                    let _ = runtime.core.record_market_degraded(failure);
                }
                if prices.is_empty() {
                    return;
                }
                apply_reward_observations(&shared, &reward_catalog, &choices, &prices);
                if let Ok(mut runtime) = shared.lock() {
                    let _ = runtime
                        .core
                        .record_market_ready(prices.len(), now.to_string());
                }
                emit();
            });
        });
    })
}

/// Price the whole relic pool while the mission is still being played.
///
/// The pool is known when the relics load and the reward screen is minutes away, so there is time
/// to be unhurried and polite about it. Doing this later, when the cards are actually on screen,
/// is what made every card show a dash for the first seconds of a fifteen-second window.
fn spawn_market_price_warm(pool: &[RewardCatalogEntry], price_cache: &MarketPriceCache) {
    let names = pool
        .iter()
        .map(|entry| entry.name.clone())
        .collect::<Vec<_>>();
    if names.is_empty() {
        return;
    }
    let price_cache = price_cache.clone();
    std::thread::spawn(move || {
        if let Some(market) = warframe_acquisition::WarframeMarketHttp::new() {
            price_cache.warm(&market, &names, warframe_acquisition::MARKET_MIN_GAP);
        }
    });
}

fn apply_reward_observations(
    shared: &SharedRuntime,
    catalog: &[RewardCatalogEntry],
    observations: &[RewardObservation],
    prices: &BTreeMap<String, u32>,
) {
    let Ok(mut runtime) = shared.lock() else {
        return;
    };
    let Ok(view) = runtime.core.current_view() else {
        return;
    };
    // One snapshot per publish, so two cards of one item cannot disagree. Taken only while marks
    // are on; a failed lookup costs the cards nothing rather than leaving one half-joined.
    let marks = runtime
        .preferences
        .mastery_marks
        .then(|| runtime.core.mastery_view().ok())
        .flatten();
    let candidates = observations
        .iter()
        .filter_map(|observation| {
            let ducats = catalog
                .iter()
                .find(|entry| {
                    warframe_acquisition::reward_name_matches(&entry.name, &observation.name)
                })
                .map_or(0, |entry| entry.ducats);
            let owned = view
                .collection()
                .items()
                .iter()
                .find(|item| {
                    warframe_acquisition::holding_matches_reward(item.name(), &observation.name)
                })
                .map_or(0, |item| item.quantity());
            RewardCandidate::new(
                &observation.name,
                prices.get(&observation.name).copied().unwrap_or(0),
                ducats,
                owned,
                marks
                    .as_ref()
                    .and_then(|marks| marks.reward_mark(&observation.name)),
                observation.confidence,
            )
            .ok()
        })
        .collect();
    let _ = runtime.core.apply_reward_candidates(candidates);
}

/// A string that stays the same while the log grows and changes when the log is replaced.
///
/// The monitor resumes at a byte offset, so it has to be able to tell "the same file, longer" from
/// "a new file that happens to be at the same path": getting that wrong either re-reads the whole
/// log or silently skips the start of a new one.
///
/// This was `dev:ino`, which is exactly the right answer and does not exist on Windows. Creation
/// time is the portable stand-in: the game rotates `EE.log` by writing a new file, which gets a new
/// creation time, while appending to the open one does not. Where the platform has no creation time
/// the path alone still distinguishes logs; only rotation-in-place goes unnoticed, and the length
/// check the caller already does catches the truncation that comes with it.
///
/// Seconds, not the full precision the platform offers: under Wine the reported creation time
/// jitters by a few hundred microseconds between reads of the same unmodified file, which would
/// make every poll look like a rotation and re-read the log from zero. A rotation and the append
/// before it cannot share a second and also matter, since the replacement log starts empty, so the
/// length check catches it either way.
pub(crate) fn log_identity(path: &Path, metadata: &fs::Metadata) -> String {
    let created = metadata
        .created()
        .ok()
        .and_then(|created| created.duration_since(UNIX_EPOCH).ok())
        .map(|since| since.as_secs());
    match created {
        Some(created) => format!("{}:{created}", path.display()),
        None => path.display().to_string(),
    }
}

/// Whether the log line about the followed EE.log path differs from the last one emitted.
///
/// The resolution debug line exists to explain which game the monitor is following (Wine prefix
/// surprises are the usual cause for confusion), so it must print when that state changes
/// (pid found, pid lost, another pid, another path) and stay silent while the same path is
/// being polled at up to ten times a second.
fn monitor_path_changed(
    tracked: Option<&(u32, Option<PathBuf>)>,
    pid: u32,
    path: Option<&Path>,
) -> bool {
    match (tracked, path) {
        (None, _) => true,
        (Some((tracked_pid, _)), None) => *tracked_pid != pid,
        (Some((tracked_pid, Some(tracked))), Some(path)) => {
            *tracked_pid != pid || tracked.as_path() != path
        }
        (Some(_), Some(_)) => false,
    }
}

pub(crate) fn build_monitor_input(
    machine: &MonitorMachine,
    now: u64,
    pid: u32,
    path: Option<PathBuf>,
) -> (MonitorInput, Vec<u8>) {
    let Some(path) = path else {
        return (MonitorInput::running(now, pid, None), Vec::new());
    };
    let metadata = match fs::metadata(&path) {
        Ok(metadata) => metadata,
        Err(error) => {
            log::warn!("monitor: EE.log open failed: {error}");
            return (MonitorInput::running_with_log_error(now, pid), Vec::new());
        }
    };
    let identity = log_identity(&path, &metadata);
    if machine.process_pid() != Some(pid) {
        return (
            MonitorInput::running(
                now,
                pid,
                Some(LogObservation::new(identity, metadata.len(), Vec::new())),
            ),
            Vec::new(),
        );
    }
    let offset = if machine.log_identity() == Some(identity.as_str())
        && metadata.len() >= machine.log_offset()
    {
        machine.log_offset()
    } else {
        0
    };
    if metadata.len() == offset {
        return (
            MonitorInput::running(
                now,
                pid,
                Some(LogObservation::new(identity, offset, Vec::new())),
            ),
            Vec::new(),
        );
    }
    let mut file = match fs::File::open(path) {
        Ok(file) => file,
        Err(error) => {
            log::warn!("monitor: EE.log open failed: {error}");
            return (MonitorInput::running_with_log_error(now, pid), Vec::new());
        }
    };
    if file.seek(SeekFrom::Start(offset)).is_err() {
        return (MonitorInput::running_with_log_error(now, pid), Vec::new());
    }
    let requested = (metadata.len() - offset).min(1024 * 1024);
    let mut bytes = Vec::with_capacity(requested as usize);
    if file.take(requested).read_to_end(&mut bytes).is_err() {
        return (MonitorInput::running_with_log_error(now, pid), Vec::new());
    }
    // A read from zero means the log changed identity under the same process: a rotation, or the
    // path resolution settling on a different Wine prefix's EE.log. Everything from before this
    // process was attached is not this session's events, and replaying it as if it were is the
    // whole of the 2026-08-22 ghost report: an hours-old fissure armed the poller, ran the
    // reward pipeline against a screen that was not there, and left health degraded for a game
    // that was never running.
    let mut observation_len = offset + bytes.len() as u64;
    if offset == 0 {
        let created_unix = metadata
            .created()
            .ok()
            .and_then(|created| created.duration_since(std::time::UNIX_EPOCH).ok())
            .map(|since| since.as_secs());
        match ee_log_rotation_keep_from(&bytes, created_unix, machine.attached_since()) {
            Some(0) => {}
            Some(keep) => {
                log::warn!(
                    "monitor: EE.log changed identity under the game process; skipping {} bytes \
                     that predate this session",
                    keep
                );
                bytes.drain(..keep);
            }
            None => {
                log::warn!(
                    "monitor: EE.log changed identity to a log from an earlier session; skipping \
                     all {} bytes",
                    bytes.len()
                );
                bytes.clear();
                // Past this read, not just up to it: a stale file larger than the read cap would
                // otherwise hand its remainder over one incremental chunk at a time.
                observation_len = metadata.len();
            }
        }
    }
    let log_bytes = bytes.clone();
    (
        MonitorInput::running(
            now,
            pid,
            Some(LogObservation::new(identity, observation_len, bytes)),
        ),
        log_bytes,
    )
}

/// A generation token captured by every worker and publication owned by one monitor run.
#[derive(Clone, Debug)]
pub(crate) struct MonitorGeneration {
    id: u64,
    current: Arc<AtomicU64>,
    stop: Arc<std::sync::atomic::AtomicBool>,
    publication: Arc<Mutex<()>>,
}

impl MonitorGeneration {
    pub fn new(id: u64, current: Arc<AtomicU64>) -> Self {
        current.store(id, Ordering::Release);
        Self {
            id,
            current,
            stop: Arc::new(std::sync::atomic::AtomicBool::new(false)),
            publication: Arc::new(Mutex::new(())),
        }
    }


    pub fn request_stop(&self) {
        let _publication = self
            .publication
            .lock()
            .unwrap_or_else(|error| error.into_inner());
        self.stop.store(true, Ordering::Release);
    }

    pub fn is_current(&self) -> bool {
        !self.stop.load(Ordering::Acquire) && self.current.load(Ordering::Acquire) == self.id
    }

    pub fn publish(&self, publication: impl FnOnce()) -> bool {
        let _publication = self
            .publication
            .lock()
            .unwrap_or_else(|error| error.into_inner());
        if !self.is_current() {
            return false;
        }
        publication();
        true
    }
}


