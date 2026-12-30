use std::sync::{LazyLock, Mutex};
use tauri::{Emitter, Manager, PhysicalPosition, PhysicalSize, WebviewWindow};

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct OverlayGeometry {
    pub x: i32,
    pub y: i32,
    pub width: u32,
    pub height: u32,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct WindowRect {
    pub x: i32,
    pub y: i32,
    pub width: u32,
    pub height: u32,
}

/// Height of the compact value strip at the top of the reward cards.
const OVERLAY_HEIGHT: f32 = 42.0 / 1080.0;

/// Align the value strip with the calibrated reward card block.
pub fn reward_overlay_geometry(
    screen_width: u32,
    screen_height: u32,
    screen_x: i32,
    screen_y: i32,
    cards: usize,
) -> OverlayGeometry {
    let fraction = |value: f32, of: u32| f64::from(value) * f64::from(of);
    let width = f64::from(crate::reward_ocr::card_block_width(cards, screen_height)).round() as u32;
    let height = (f64::from(OVERLAY_HEIGHT) * f64::from(screen_height)).round() as u32;
    let x = screen_x
        + i32::try_from(
            f64::from(crate::reward_ocr::card_block_left(
                cards,
                screen_width,
                screen_height,
            ))
            .round() as i64,
        )
        .unwrap_or_default();
    let y = screen_y
        + i32::try_from(
            fraction(202.0 / 1080.0, screen_height).round() as i64,
        )
        .unwrap_or_default();
    OverlayGeometry {
        x,
        y,
        width,
        height,
    }
}

fn overlay_geometry(
    window: &WebviewWindow,
    cards: usize,
    game_rect: Option<WindowRect>,
) -> tauri::Result<Option<OverlayGeometry>> {
    let monitor = if game_rect.is_none() {
        window
            .primary_monitor()?
            .or(window.current_monitor()?)
            .or_else(|| window.available_monitors().ok()?.into_iter().next())
    } else {
        None
    };
    Ok(game_rect
        .map(|rect| reward_overlay_geometry(rect.width, rect.height, rect.x, rect.y, cards))
        .or_else(|| {
            monitor.map(|monitor| {
                let size = monitor.size();
                let position = monitor.position();
                reward_overlay_geometry(size.width, size.height, position.x, position.y, cards)
            })
        }))
}

/// The kiosk overlay's rectangle: the game window, all of it.
///
/// The reward strip spans only the card block because its columns line up with cards that never
/// move. The kiosk chips ride a scrolling grid, so they have to move *inside* the overlay window
/// rather than have the window moved under them, which only works if the window owns the whole
/// game rect to scroll within.
pub fn kiosk_overlay_geometry(
    screen_width: u32,
    screen_height: u32,
    screen_x: i32,
    screen_y: i32,
) -> OverlayGeometry {
    OverlayGeometry {
        x: screen_x,
        y: screen_y,
        width: screen_width,
        height: screen_height,
    }
}



/// What to tell the player when the game window could not be located.
///
/// On Windows an exclusive-fullscreen game owns the display outright: it is absent from the
/// window enumeration and no window style draws above it, so borderless is the fix.
///
/// On Linux the advice is the same but the reason is different. A native Wayland game is
/// invisible to X11 window enumeration no matter what mode it is in, so the capture path falls
/// back to casting the monitor, which only lines up with the cards when the game fills that
/// monitor. This used to return `None` on every non-Windows platform, so the one user who hit
/// it was told nothing at all.
pub const fn placement_notice(
    exact_window_found: bool,
    session: crate::reward_capture::SessionKind,
) -> Option<&'static str> {
    if exact_window_found {
        return None;
    }
    if cfg!(windows) {
        return Some(
            "Warframe window not found. Set Display Mode to Borderless in the game's options; \
             the overlay cannot draw over exclusive fullscreen.",
        );
    }
    match session {
        crate::reward_capture::SessionKind::Wayland => Some(
            "Warframe window not found. On Wayland the overlay reads the whole monitor, so set \
             Display Mode to Borderless (or Fullscreen) and keep the game on one screen.",
        ),
        crate::reward_capture::SessionKind::X11 => {
            Some("Warframe window not found. Set Display Mode to Borderless in the game's options.")
        }
    }
}

fn configure_reward_overlay(
    window: &WebviewWindow,
    geometry: Option<OverlayGeometry>,
) -> tauri::Result<()> {
    if let Some(geometry) = geometry {
        window.set_size(PhysicalSize::new(geometry.width, geometry.height))?;
        window.set_position(PhysicalPosition::new(geometry.x, geometry.y))?;
    }
    // The three that make this a strip over a game rather than a window: no activation (so clicking
    // nothing steals the game's focus), no hit testing (so the pointer passes through), topmost.
    // On Windows these are exactly `WS_EX_NOACTIVATE`, `WS_EX_TRANSPARENT | WS_EX_LAYERED` and
    // `WS_EX_TOPMOST`; re-asserting topmost on every show is what recovers the z-order after the
    // game has been alt-tabbed back to the front.
    window.set_focusable(false)?;
    window.set_ignore_cursor_events(true)?;
    window.set_always_on_top(true)?;
    // Escape hatch for the one failure this cannot be tested for from here: a WebView2 child HWND
    // under `WS_EX_LAYERED` with no layer attributes is the likeliest way `transparent: true` comes
    // out invisible or black on a real Windows machine. Setting a colour makes the strip opaque,
    // uglier but readable, and costs nothing when unset.
    if std::env::var_os("TENNOSCOPE_OPAQUE_OVERLAY").is_some() {
        window.set_background_color(Some(tauri::window::Color(14, 16, 22, 255)))?;
    }
    Ok(())
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
enum GameRectOrigin {
    X11,
    MatchedCapture,
}

fn warframe_window_rect_with_origin() -> Option<(WindowRect, GameRectOrigin)> {
    use crate::reward_capture::{GameRectSource, x11::X11Capture};
    preferred_game_rect(
        X11Capture::new().game_rect().ok(),
        crate::reward_ocr::latest_matched_rect(),
    )
}

fn preferred_game_rect(
    x11_rect: Option<WindowRect>,
    matched_rect: Option<WindowRect>,
) -> Option<(WindowRect, GameRectOrigin)> {
    x11_rect
        .map(|rect| (rect, GameRectOrigin::X11))
        .or_else(|| matched_rect.map(|rect| (rect, GameRectOrigin::MatchedCapture)))
}




/// Both ends of the overlay's life are traced, because "the overlay lingered" has several possible
/// owners (the poller not noticing the screen went, the monitor not acting on it, or the hide
/// call itself not taking effect), and they are indistinguishable from outside.
fn trace_overlay(action: &str) {
    log::debug!("[DEBUG-overlay] {action}");
}

#[derive(Clone, Copy, Debug, Default, serde::Serialize)]
pub(super) struct RewardOverlayVisibility {
    visible: bool,
    cards: usize,
    revision: u64,
}

#[derive(Default)]
struct RewardStrip {
    visibility: RewardOverlayVisibility,
    last_live_cards: Option<usize>,
}

static REWARD_STRIP: LazyLock<Mutex<RewardStrip>> = LazyLock::new(Mutex::default);


#[derive(Clone, Copy)]
enum RewardChange {
    Live(usize),
    Preview,
    Hide,
}

type RewardReply = Result<RewardOverlayVisibility, String>;

fn reward_action<'a>(
    strip: &'a Mutex<RewardStrip>,
    change: RewardChange,
    native: impl FnOnce(Option<usize>) -> Result<(), String> + 'a,
    emit: impl FnOnce(RewardOverlayVisibility) + 'a,
) -> impl FnOnce() -> RewardReply + 'a {
    move || {
        use crate::reward_ocr::MAX_CARDS;
        let cards = match change {
            RewardChange::Live(cards @ 1..=MAX_CARDS) => Some(cards),
            RewardChange::Live(_) => return Err("invalid reward strip width".to_owned()),
            RewardChange::Preview => {
                Some(strip.lock().unwrap().last_live_cards.unwrap_or(MAX_CARDS))
            }
            RewardChange::Hide => None,
        };
        native(cards)?;
        let visibility = {
            let mut strip = strip.lock().unwrap();
            if let RewardChange::Live(count) = change {
                strip.last_live_cards = Some(count);
            }
            strip.visibility = RewardOverlayVisibility {
                visible: cards.is_some(),
                cards: cards.unwrap_or_default(),
                revision: strip.visibility.revision + 1,
            };
            strip.visibility
        };
        emit(visibility);
        Ok(visibility)
    }
}

fn set_reward_window_visible(window: &WebviewWindow, visible: bool) -> tauri::Result<()> {
    #[cfg(not(target_os = "linux"))]
    if visible {
        window.show()
    } else {
        window.hide()
    }
}

fn apply_reward_window(
    window: &WebviewWindow,
    cards: Option<usize>,
    game_rect: Option<WindowRect>,
) -> tauri::Result<()> {
    let Some(cards) = cards else {
        trace_overlay("hide");
        return set_reward_window_visible(window, false);
    };
    trace_overlay(&format!("show cards={cards}"));
    let geometry = overlay_geometry(window, cards, game_rect)?;
    configure_reward_overlay(window, geometry)?;
    set_reward_window_visible(window, true)?;
    // On Windows a show can drop the strip out of the topmost band. Restacking does
    // not change whether it is visible.
    if let Err(error) = window.set_always_on_top(true) {
        log::warn!("Could not restack the reward overlay: {error}");
    }
    Ok(())
}

fn queue_reward_change(
    app: &tauri::AppHandle,
    change: RewardChange,
    done: impl FnOnce(RewardReply) + Send + 'static,
) -> Result<Option<&'static str>, String> {
    let window = app
        .get_webview_window("reward-overlay")
        .ok_or("reward overlay window is unavailable")?;
    let located = match change {
        RewardChange::Hide => None,
        _ => warframe_window_rect_with_origin(),
    };
    let notice = match change {
        RewardChange::Live(_) => placement_notice(
            matches!(located, Some((_, GameRectOrigin::X11))),
            crate::reward_capture::session_kind(),
        ),
        _ => None,
    };
    let publisher = app.clone();
    let action = reward_action(
        &REWARD_STRIP,
        change,
        move |cards| {
            apply_reward_window(&window, cards, located.map(|(rect, _)| rect))
                .map_err(|e| e.to_string())?;
            if window.is_visible().map_err(|e| e.to_string())? != cards.is_some() {
                return Err("reward overlay visibility did not change as requested".to_owned());
            }
            Ok(())
        },
        move |snapshot| {
            if let Err(error) = publisher.emit("reward-overlay-visibility", snapshot) {
                log::warn!("Could not report reward overlay visibility: {error}");
            }
        },
    );
    app.run_on_main_thread(move || done(action()))
        .map_err(|e| e.to_string())?;
    Ok(notice)
}

fn log_window_error<T>(result: Result<T, String>) -> Option<T> {
    result
        .inspect_err(|error| log::warn!("Reward overlay: {error}"))
        .ok()
}

fn monitor_reward_change(app: &tauri::AppHandle, change: RewardChange) -> Option<&'static str> {
    log_window_error(queue_reward_change(app, change, |reply| {
        log_window_error(reply);
    }))
    .flatten()
}

pub fn show_reward_overlay(app: &tauri::AppHandle, cards: usize) -> Option<&'static str> {
    monitor_reward_change(app, RewardChange::Live(cards))
}

pub fn hide_reward_overlay(app: &tauri::AppHandle) {
    monitor_reward_change(app, RewardChange::Hide);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reward_overlay_geometry_centers_on_reference_card_border() {
        // Reference screenshot: card border at y=223 on a 1080p image.
        let geometry = super::reward_overlay_geometry(1920, 1080, 0, 0, 4);
        assert_eq!(geometry.y, 202);
        assert_eq!(geometry.y + geometry.height as i32 / 2, 223);
        let scaled = super::reward_overlay_geometry(3840, 2160, 0, 0, 4);
        assert_eq!(scaled.y, 404);
        assert_eq!(scaled.height, 84);
    }
}
