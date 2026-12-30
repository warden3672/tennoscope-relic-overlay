//! Where the game's rectangle and the game's pixels come from.

pub mod availability;
#[cfg(windows)]
pub mod dxgi;
pub mod geometry;
pub mod x11;

use std::ffi::OsStr;
use std::sync::Mutex;

use crate::overlay_window::WindowRect;

/// Which display server this session is, which decides where frames can come from.
///
/// Not "which display server the game is on": a Wayland session runs XWayland too, so the game
/// may be an X11 client on a Wayland desktop. That is a separate question, answered by whether
/// X11 enumeration finds a window; see `game_rect`.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum SessionKind {
    X11,
    Wayland,
}

impl SessionKind {
    /// A stable short name for the report header and the logs.
    pub const fn label(self) -> &'static str {
        match self {
            Self::X11 => "x11",
            Self::Wayland => "wayland",
        }
    }
}

/// Decide the session from the two variables that describe it.
///
/// `WAYLAND_DISPLAY` first: the compositor sets it for every client it accepts, so its presence
/// is positive evidence. `XDG_SESSION_TYPE` is the fallback rather than the primary because a
/// compositor started outside a session manager may not set it at all.
///
/// Split from `session_kind` so the decision is testable without touching the environment.
pub fn session_kind_from(
    wayland_display: Option<&OsStr>,
    session_type: Option<&OsStr>,
) -> SessionKind {
    if wayland_display.is_some_and(|display| !display.is_empty()) {
        return SessionKind::Wayland;
    }
    if session_type.is_some_and(|kind| kind.eq_ignore_ascii_case("wayland")) {
        return SessionKind::Wayland;
    }
    SessionKind::X11
}

/// The session this process is actually running in.
pub fn session_kind() -> SessionKind {
    session_kind_from(
        std::env::var_os("WAYLAND_DISPLAY").as_deref(),
        std::env::var_os("XDG_SESSION_TYPE").as_deref(),
    )
}

/// A whole-monitor capture, together with the geometry of the monitor it came from.
///
/// The origin travels with the pixels because the crop is computed against it: a game on a
/// monitor at a negative origin captures from a different place than its window rect alone
/// suggests, which is the bug the multi-monitor tests in `reward_ocr` pin down.
pub struct MonitorFrame {
    pub image: image::RgbaImage,
    pub origin_x: i32,
    pub origin_y: i32,
    pub width: u32,
    pub height: u32,
}

/// Where the game's window is, in the desktop's own coordinates.
///
/// Separate from the frame source because the two fail independently: on a Wayland session an
/// XWayland game still yields a real rect from X11 and must capture that drawable directly.
pub trait GameRectSource {
    fn game_rect(&mut self) -> Result<WindowRect, &'static str>;
}

/// Where the game's pixels come from.
pub trait GameFrameSource {
    /// Capture the monitor that contains `rect`.
    fn capture_monitor(&mut self, rect: WindowRect) -> Result<MonitorFrame, &'static str>;
}

/// Which source supplied the game's rectangle.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum RectOrigin {
    X11,
    Wayland,
    Portal,
}

impl RectOrigin {
    pub const fn label(self) -> &'static str {
        match self {
            Self::X11 => "x11",
            Self::Wayland => "wayland",
            Self::Portal => "portal",
        }
    }
}

/// Which API supplied the captured pixels.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum FrameBackend {
    X11,
    #[cfg(windows)]
    Dxgi,
    Wayland,
    Kwin,
    Portal,
}

impl FrameBackend {
    #[cfg(windows)]
    const NATIVE_WINDOW: Self = Self::Dxgi;
    #[cfg(not(windows))]
    const NATIVE_WINDOW: Self = Self::X11;

    pub const fn label(self) -> &'static str {
        match self {
            Self::X11 => "x11",
            #[cfg(windows)]
            Self::Dxgi => "dxgi",
            Self::Wayland => "wayland",
            Self::Kwin => "kwin",
            Self::Portal => "portal",
        }
    }
}



/// One native-Wayland pixel source, and the rectangle source that comes with it.
///
/// A rung is inert data so that [`WAYLAND_LADDER`] can be the single statement of precedence:
/// both the probing in `GameCapture::backend_availability` and the selection in
/// [`capture_sources`] walk it in order. Before, each expressed the order in its own way (a
/// short-circuit chain and an `if` ladder), and a backend added to one but not the other would
/// be probed and never chosen, or chosen and never probed.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
struct WaylandRung {
    rect_origin: RectOrigin,
    frame_backend: FrameBackend,
}

/// The whole-monitor backends, ordered by what they cost the player.
///
/// A native Wayland client's window geometry no client may ask for, so every rung captures a
/// whole monitor. wlroots and KWin capture silently; the portal costs a permission grant and
/// lights a screen-sharing indicator for as long as it lives, so it is last. Gameplay capture
/// must never open a chooser mid-mission, which is why the portal rung is offered only when a
/// session the player already authorized is still held.
const WAYLAND_LADDER: [WaylandRung; 3] = [
    WaylandRung {
        rect_origin: RectOrigin::Wayland,
        frame_backend: FrameBackend::Wayland,
    },
    WaylandRung {
        // KWin reports logical output geometry, the same coordinate space wlroots reports.
        rect_origin: RectOrigin::Wayland,
        frame_backend: FrameBackend::Kwin,
    },
    WaylandRung {
        rect_origin: RectOrigin::Portal,
        frame_backend: FrameBackend::Portal,
    },
];

/// What this desktop can actually offer, decided before any capture is attempted.
///
/// Passed as data rather than probed inside the decision so precedence is testable without a
/// compositor, and so each backend is asked about exactly once per poll.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct BackendAvailability {
    /// wlroots `zwlr_screencopy_manager_v1`.
    pub direct_wayland: bool,
    /// KWin's ScreenShot2 service, at a version this program can use.
    pub kwin: bool,
    /// A portal session the player already authorized, still held by the worker.
    pub portal_session: bool,
}

impl BackendAvailability {
    /// Nothing beyond X11 is on offer, and nothing will be asked.
    pub const NONE: Self = Self {
        direct_wayland: false,
        kwin: false,
        portal_session: false,
    };

    /// Whether one whole-monitor backend is on offer.
    ///
    /// Native-window capture is decided by window discovery before this struct is consulted.
    const fn offers(self, backend: FrameBackend) -> bool {
        match backend {
            FrameBackend::X11 => false,
            #[cfg(windows)]
            FrameBackend::Dxgi => false,
            FrameBackend::Wayland => self.direct_wayland,
            FrameBackend::Kwin => self.kwin,
            FrameBackend::Portal => self.portal_session,
        }
    }

}

/// Decide where native-Wayland geometry and pixels come from.
///
/// X11 wins whenever it finds the game: it provides the actual window rectangle, so an XWayland
/// Warframe never needs a Wayland backend at all. Otherwise the game is a native Wayland client
/// and the choice is the first rung of [`WAYLAND_LADDER`] this desktop offers.
pub fn capture_sources(
    session: SessionKind,
    x11_found: bool,
    available: BackendAvailability,
) -> Option<(RectOrigin, FrameBackend)> {
    if x11_found {
        return Some((RectOrigin::X11, FrameBackend::NATIVE_WINDOW));
    }
    if session == SessionKind::X11 {
        return None;
    }
    WAYLAND_LADDER
        .into_iter()
        .find(|rung| available.offers(rung.frame_backend))
        .map(|rung| (rung.rect_origin, rung.frame_backend))
}

#[derive(Debug, Eq, PartialEq)]
struct CaptureChoice {
    rect_origin: RectOrigin,
    frame_backend: FrameBackend,
    x11_rect: Option<WindowRect>,
}

fn capture_choice(
    session: SessionKind,
    x11_rect: Result<WindowRect, &'static str>,
    available: BackendAvailability,
) -> Result<CaptureChoice, &'static str> {
    match x11_rect {
        Ok(rect) => Ok(CaptureChoice {
            rect_origin: RectOrigin::X11,
            frame_backend: FrameBackend::NATIVE_WINDOW,
            x11_rect: Some(rect),
        }),
        Err(reason) => {
            let Some((rect_origin, frame_backend)) = capture_sources(session, false, available)
            else {
                // On a Wayland session the X11 lookup failing is expected and uninformative;
                // what the player needs to know is that no pixel source is usable at all.
                return Err(if session == SessionKind::Wayland {
                    NO_WAYLAND_BACKEND
                } else {
                    reason
                });
            };
            Ok(CaptureChoice {
                rect_origin,
                frame_backend,
                x11_rect: None,
            })
        }
    }
}

/// What a native-Wayland player sees when nothing can capture the screen.
///
/// Names the one action that fixes it, because every silent backend is either absent or
/// unauthorized at this point and the portal has no session to fall back on.
pub const NO_WAYLAND_BACKEND: &str =
    "Desktop capture permission is required for native Wayland Warframe";

/// Everything about a capture that decides which pixels get read.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct CaptureShape {
    pub origin: RectOrigin,
    pub frame_backend: FrameBackend,
    pub rect: WindowRect,
    pub monitor_x: i32,
    pub monitor_y: i32,
    pub monitor_width: u32,
    pub monitor_height: u32,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
enum CaptureLogLevel {
    Info,
    Debug,
}

fn capture_log_level(changed: bool) -> CaptureLogLevel {
    if changed {
        CaptureLogLevel::Info
    } else {
        CaptureLogLevel::Debug
    }
}

fn capture_shapes_changed(previous: &[CaptureShape], current: &[CaptureShape]) -> bool {
    previous != current
}

/// Update one capture instance's Info-suppression state and report whether its shape list changed.
fn update_capture_shapes(previous: &mut Vec<CaptureShape>, current: Vec<CaptureShape>) -> bool {
    let changed = capture_shapes_changed(previous, &current);
    *previous = current;
    changed
}

/// The latest successful capture geometry for Task 11's process-wide report header.
///
/// This snapshot never decides log level: each `GameCapture` owns its own suppression state.
static LATEST_CAPTURE_SHAPE_FOR_REPORT: Mutex<Option<CaptureShape>> = Mutex::new(None);



/// Record the capture geometry.
///
/// At Info when the shape changes, so a stable-build report carries the one line that
/// distinguishes "no window" from "wrong monitor" from "captured a helper window", the
/// distinction the 2026-08-22 report could not make. At Debug otherwise, because the poller
/// re-captures the same monitor every 400ms and a line per poll would evict the history.
fn trace_capture(shape: CaptureShape, visible: &geometry::VisibleRegion, changed: bool) {
    let mut latest = LATEST_CAPTURE_SHAPE_FOR_REPORT
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner());
    *latest = Some(shape);
    drop(latest);
    let line = capture_geometry_line(shape, visible);
    match capture_log_level(changed) {
        CaptureLogLevel::Info => log::info!("{line}"),
        CaptureLogLevel::Debug => log::debug!("{line}"),
    }
}

fn capture_geometry_line(shape: CaptureShape, visible: &geometry::VisibleRegion) -> String {
    format!(
        "[DEBUG-capture] rect source {} capture backend {} window={},{} {}x{} monitor={},{} {}x{} region={:?}",
        shape.origin.label(),
        shape.frame_backend.label(),
        shape.rect.x,
        shape.rect.y,
        shape.rect.width,
        shape.rect.height,
        shape.monitor_x,
        shape.monitor_y,
        shape.monitor_width,
        shape.monitor_height,
        visible,
    )
}

fn prepare_captures(
    captures: Vec<(WindowRect, MonitorFrame)>,
) -> Result<Vec<(WindowRect, MonitorFrame, geometry::VisibleRegion)>, &'static str> {
    let prepared = captures
        .into_iter()
        .filter_map(|(rect, monitor)| {
            let visible = geometry::visible_region(
                rect,
                monitor.origin_x,
                monitor.origin_y,
                monitor.width,
                monitor.height,
            )?;
            Some((rect, monitor, visible))
        })
        .collect::<Vec<_>>();
    if prepared.is_empty() {
        Err("the game window is not on any monitor")
    } else {
        Ok(prepared)
    }
}

/// The live capture path: rect from whichever source can answer, pixels from whichever backend
/// this session supports.
///
/// Holds its backends rather than rebuilding them per poll, because the portal session is
/// expensive to negotiate and must not be renegotiated every two seconds.
pub struct GameCapture {
    session: SessionKind,
    x11: x11::X11Capture,
    last_shapes: Vec<CaptureShape>,
    #[cfg(windows)]
    dxgi: dxgi::DxgiCapture,
}

impl Default for GameCapture {
    fn default() -> Self {
        Self::new()
    }
}

impl GameCapture {
    pub fn new() -> Self {
        Self {
            session: session_kind(),
            x11: x11::X11Capture::new(),
            last_shapes: Vec::new(),
            #[cfg(windows)]
            dxgi: dxgi::DxgiCapture::new(),
        }
    }



    /// Every plausible game rectangle and its window-sized frame.
    pub fn capture_candidates(&mut self) -> Result<Vec<CapturedFrame>, &'static str> {
        let x11_rect = self.x11.game_rect();
        // Only a native-Wayland game needs a whole-monitor backend; anything else is answered.
        let needs_wayland_backend = x11_rect.is_err() && self.session == SessionKind::Wayland;

        #[cfg(not(target_os = "linux"))]
        let available = {
            let _ = needs_wayland_backend;
            BackendAvailability::NONE
        };

        let CaptureChoice {
            rect_origin,
            frame_backend,
            x11_rect,
        } = capture_choice(self.session, x11_rect, available)?;

        #[cfg(windows)]
        let captures = {
            let rect = x11_rect.ok_or("no Warframe window found")?;
            vec![(rect, self.dxgi.capture_monitor(rect)?)]
        };
        // Other non-Linux platforms retain xcap monitor capture. Windows never compiles it.
        #[cfg(not(any(target_os = "linux", windows)))]
        let captures = {
            let rect = x11_rect.ok_or("no Warframe window found")?;
            let monitor = self.x11.capture_monitor(rect)?;
            vec![(rect, monitor)]
        };

        let prepared = prepare_captures(captures)?
            .into_iter()
            .map(|(rect, monitor, visible)| {
                let shape = CaptureShape {
                    origin: rect_origin,
                    frame_backend,
                    rect,
                    monitor_x: monitor.origin_x,
                    monitor_y: monitor.origin_y,
                    monitor_width: monitor.width,
                    monitor_height: monitor.height,
                };
                (rect, monitor, visible, shape)
            })
            .collect::<Vec<_>>();
        let current_shapes = prepared
            .iter()
            .map(|(_, _, _, shape)| *shape)
            .collect::<Vec<_>>();
        let changed = update_capture_shapes(&mut self.last_shapes, current_shapes);
        let candidates = prepared
            .into_iter()
            .map(|(rect, monitor, visible, shape)| {
                trace_capture(shape, &visible, changed);
                CapturedFrame {
                    rect,
                    image: geometry::window_frame_from_monitor(
                        &monitor.image,
                        monitor.width,
                        monitor.height,
                        rect,
                        visible,
                    ),
                    rect_origin,
                    frame_backend,
                }
            })
            .collect();
        Ok(candidates)
    }
}

/// Whether the current session exposes a capturable Warframe X11/XWayland window.
///
/// This only probes window discovery; it does not capture a frame or retain mutable capture state.
pub fn x11_game_window_available() -> bool {
    x11::X11Capture::new().game_rect().is_ok()
}

/// One OCR candidate with the exact geometry and sources that produced it.
pub struct CapturedFrame {
    pub rect: WindowRect,
    pub image: image::DynamicImage,
    pub rect_origin: RectOrigin,
    pub frame_backend: FrameBackend,
}

