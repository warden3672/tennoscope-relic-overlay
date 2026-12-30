//! Turning a whole-monitor capture into a window-sized frame.
//!
//! Every backend in this module captures a whole monitor and hands the window rect alongside it,
//! so the transform from "these are the monitor's pixels" to "this is the game window" is the
//! same arithmetic whatever produced the frame. It lives next to the backends because it is the
//! second half of a capture, not the first half of a read: OCR downstream only ever sees a
//! window-sized frame.
//!
//! The whole monitor is captured and cropped here rather than through `capture_region`, because
//! `capture_region` ignored which monitor it was asked. Measured on a two-output XWayland desktop
//! with xcap 0.9.8: `HDMI-A-1` at origin (0,0) and `HDMI-A-2` at (1920,0), and
//! `capture_region(0, 0, 1920, 1080)` returned byte-identical frames for both. Both of them
//! were `HDMI-A-1`'s pixels, so a game on any monitor but the first read the first monitor's
//! pixels, every card missed the relic pool, and the overlay never appeared while the log
//! showed a poller running normally: precisely the 2026-08-20 report, where the four cards were
//! sitting on the second monitor and read as `WOH DIGeil` and similar.
//!
//! Capturing the monitor rather than the window is also what avoids a stale frame: xcap's
//! `Window::capture_image` returns one for game windows on Windows (xcap#131), and a reward screen
//! read from a stale frame is a reward screen read from whatever was on screen a moment ago.

use crate::overlay_window::WindowRect;

/// The part of the game window that is actually on this monitor.
///
/// `capture_region` rejects a region that reaches past the monitor rather than clipping it, so a
/// game in windowed mode sitting even one pixel off the edge, which is ordinary because the title bar
/// gets dragged, makes every capture fail with "could not capture the game window". Clamping the
/// offset alone is worse than failing: the region would then be captured from the wrong place and
/// the reward crops would silently read the pixels next to the cards.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub(crate) struct VisibleRegion {
    x: u32,
    y: u32,
    width: u32,
    height: u32,
    /// Where the captured piece belongs within the window-sized frame.
    paste_x: u32,
    paste_y: u32,
}

pub(crate) fn visible_region(
    rect: WindowRect,
    origin_x: i32,
    origin_y: i32,
    monitor_width: u32,
    monitor_height: u32,
) -> Option<VisibleRegion> {
    let (x, width, paste_x) = visible_axis(rect.x, origin_x, rect.width, monitor_width)?;
    let (y, height, paste_y) = visible_axis(rect.y, origin_y, rect.height, monitor_height)?;
    (width > 0 && height > 0).then_some(VisibleRegion {
        x,
        y,
        width,
        height,
        paste_x,
        paste_y,
    })
}

/// One axis of the clip: where to capture from, how much of it is on the monitor, and how far into
/// the window-sized frame the piece belongs.
fn visible_axis(start: i32, origin: i32, span: u32, monitor: u32) -> Option<(u32, u32, u32)> {
    let offset = i64::from(start) - i64::from(origin);
    let clipped = offset.max(0);
    let visible = (offset + i64::from(span)).min(i64::from(monitor)) - clipped;
    Some((
        u32::try_from(clipped).ok()?,
        u32::try_from(visible.max(0)).ok()?,
        u32::try_from(clipped - offset).ok()?,
    ))
}

/// Cut the game window out of a whole-monitor capture and lay it into a window-sized frame.
///
/// Split from the backends because everything there talks to the compositor and everything here is
/// arithmetic on pixels. The monitor-mixup bug lived in this half but could only be reached through
/// the other, so nothing could test it; this is the seam that makes the multi-monitor case
/// assertable without a second physical screen.
pub(crate) fn window_frame_from_monitor(
    whole: &image::RgbaImage,
    monitor_width: u32,
    monitor_height: u32,
    rect: WindowRect,
    visible: VisibleRegion,
) -> image::DynamicImage {
    // A scaled display hands back the framebuffer's pixels, not the logical ones asked for: X and
    // the window manager speak in logical units, the compositor captures physical ones. The crop
    // below is in logical units, so an unscaled frame would have it read the wrong place entirely
    // and the paste after it clips rather than scales, so an oversized piece becomes a magnified
    // corner and every card reads blank, which is exactly how a working reader looks from outside.
    // Resampling the whole monitor to its logical size first is what makes the fractions mean the
    // same thing on a scaled desktop as on an unscaled one.
    let resampled;
    let whole = if whole.dimensions() == (monitor_width, monitor_height) {
        whole
    } else {
        log::debug!(
            "[DEBUG-capture] scaled capture {:?} for monitor {monitor_width}x{monitor_height}",
            whole.dimensions(),
        );
        resampled = image::imageops::resize(
            whole,
            monitor_width,
            monitor_height,
            image::imageops::FilterType::Lanczos3,
        );
        &resampled
    };
    // Crop here rather than asking `capture_region` for the piece, because it hands back the first
    // monitor's pixels whatever monitor it belongs to; see the module note above.
    let captured =
        image::imageops::crop_imm(whole, visible.x, visible.y, visible.width, visible.height)
            .to_image();
    // Paste back at the window's own origin: every crop downstream is a fraction of the *window*,
    // so the frame handed on has to be window sized even when part of it was off screen.
    let mut frame = image::RgbaImage::new(rect.width, rect.height);
    image::imageops::replace(
        &mut frame,
        &captured,
        i64::from(visible.paste_x),
        i64::from(visible.paste_y),
    );
    image::DynamicImage::ImageRgba8(frame)
}

