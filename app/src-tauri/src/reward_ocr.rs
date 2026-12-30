//! Read the four relic reward cards off the screen.
//!
//! This is the only source for the four cards. Memory cannot attribute them: the rewards are
//! resident, but nothing observed links them to a player or a screen slot, and that held whether
//! the local player was host or client. There is no per-player response record for anyone but the
//! local player, pointers to the four reward strings never cluster, and the display names sit far
//! apart with no ordered buffer.
//!
//! Reading the screen sidesteps attribution entirely, because the cards are already in screen
//! order. It is not general OCR either: EE.log names the squad's relics before the screen renders,
//! so each card only has to be matched to the nearest of roughly two dozen known rewards. A
//! garbled read still lands on the right item, which is what makes this trustworthy enough to be
//! published rather than guessed at. Only a near-exact read may name a reward outside that pool,
//! which is how a card from a relic with no known rewards still gets named.

use std::path::{Path, PathBuf};

use image::{DynamicImage, GenericImageView, GrayImage};

use warframe_acquisition::RewardCatalogEntry;

use crate::{
    overlay_window::WindowRect,
    reward_source::{CardCandidates, VisualRewardSource},
};

static LATEST_MATCHED_RECT: std::sync::Mutex<Option<WindowRect>> = std::sync::Mutex::new(None);

pub(crate) fn latest_matched_rect() -> Option<WindowRect> {
    *LATEST_MATCHED_RECT
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}

fn set_matched_rect(snapshot: &std::sync::Mutex<Option<WindowRect>>, rect: WindowRect) {
    *snapshot
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner()) = Some(rect);
}


fn clear_matched_rect(snapshot: &std::sync::Mutex<Option<WindowRect>>) {
    *snapshot
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner()) = None;
}

pub(crate) fn clear_latest_matched_rect() {
    clear_matched_rect(&LATEST_MATCHED_RECT);
}

/// Card geometry, calibrated from a labelled 1920x1080 reward screen: four cards on a 242px pitch
/// from x=478, i.e. a block centred on x=960.
///
/// These are fractions of window *height*, offset from the horizontal centre, not fractions of
/// width. Warframe scales its HUD with height and centres it horizontally, so a card's distance
/// from the centre is a fixed multiple of the window height at every aspect ratio. Fractions of
/// width only look right because they agree with these at 16:9, and disagree everywhere else.
const CARD_PITCH: f32 = 242.0 / 1080.0;
const CARD_WIDTH: f32 = 240.0 / 1080.0;
/// Centre of the card block, as a signed fraction of height from the window's horizontal centre.
/// The 1920x1080 block spans x=478 to x=1444, whose centre is x=961, one pixel right of the
/// screen centre, which is measurement noise, not an offset. Keeping the measured value rather
/// than rounding it to zero is what makes the 1920x1080 calibration reproduce exactly.
const BLOCK_CENTRE: f32 = (478.0 + (242.0 * 3.0 + 240.0) / 2.0 - 960.0) / 1080.0;


/// A full squad, and the layout the fractions above are calibrated against.
pub const MAX_CARDS: usize = 4;

/// Left edge of the card block for a squad of `cards`, in pixels from the window's left edge.
///
/// Warframe centres the block on however many cards it has, so dropping a card pulls both edges in
/// by half a pitch. That is not a detail: on a three-card screen every card sits 121px right of
/// where a four-card reader looks, which is enough for slot 0's crop to straddle the gutter and cut
/// the first title in half. Centring the block is the same statement, and it is the one that keeps
/// holding when the aspect ratio changes.
pub fn card_block_left(cards: usize, width: u32, height: u32) -> f32 {
    width as f32 / 2.0 + BLOCK_CENTRE * height as f32 - card_block_width(cards, height) / 2.0
}

/// Width of the card block for a squad of `cards`, in pixels.
pub fn card_block_width(cards: usize, height: u32) -> f32 {
    (CARD_PITCH * cards.saturating_sub(1) as f32 + CARD_WIDTH) * height as f32
}

/// The title band, measured against three captured reward screens on 2026-07-27.
///
/// This box was y=418 high 76, which was wrong at both edges. The top clipped the ascenders off
/// the first line of a two-line title, and clipped glyphs do not read as noise: they read as
/// confident wrong letters, so `Caliban Prime Chassis` came back as `Caliban Flime Gnassis`
/// (`C`->`G`, `h`->`n`) and the closed-set match had to absorb damage that was never in the pixels
/// on screen. The bottom reached past the title into the divider ornament below each card, which
/// tesseract read as a trailing `4` or `ty` on every single card, costing every read an edit.
///
/// y=408 clears the tallest ascender and height=58 stops above the divider. Thresholding cannot
/// substitute for this: clipped pixels are not on the screen to be recovered.
const TITLE_TOP: f32 = 408.0 / 1080.0;
const TITLE_HEIGHT: f32 = 58.0 / 1080.0;

/// Below this a read is still published, but its crop is kept for diagnosis. Every labelled card
/// reads exactly once the title is separated from the card art, so anything under 0.85 is an
/// anomaly worth having the pixels for.
///
/// This is debug-only crop retention, not an admission band. It must never be merged with the
/// trusted band: the trusted band decides whether a name may be published at all, while this one
/// only decides whether the pixels are worth keeping.
#[cfg(debug_assertions)]
const CROP_KEEP_BELOW: f32 = 0.85;

/// Distinguishes the crop files of concurrent readers.
///
/// Two readers are live at once whenever the log-triggered retry overlaps the poller, which is
/// exactly during the reward screen. Sharing one crop path means each deletes the other's file
/// mid-read, so the reads fail precisely when they are needed. Only the crop still touches the
/// disk, since it is what tesseract is handed, because the capture itself now stays in memory.
static SCRATCH: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(0);

fn scratch_file(kind: &str, extension: &str) -> PathBuf {
    let ticket = SCRATCH.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
    std::env::temp_dir().join(format!(
        "relic-values-{kind}-{}-{ticket}.{extension}",
        std::process::id()
    ))
}

/// The screen reader holds one capture object across its reads. The object itself is cheap; keeping
/// it here preserves per-source geometry-change suppression while each read still locates the
/// Warframe window and its current monitor again.
pub struct ScreenRewardSource {
    capture: crate::reward_capture::GameCapture,
}

impl Default for ScreenRewardSource {
    fn default() -> Self {
        Self::new()
    }
}

impl ScreenRewardSource {
    pub fn new() -> Self {
        Self {
            capture: crate::reward_capture::GameCapture::new(),
        }
    }
}

impl VisualRewardSource for ScreenRewardSource {
    fn choices(
        &mut self,
        candidates: CardCandidates<'_>,
    ) -> Result<Vec<(String, f32)>, &'static str> {
        let frames = self.capture.capture_candidates()?;
        read_capture_candidates(&frames, &LATEST_MATCHED_RECT, |frame| {
            read_cards_in(frame, candidates)
        })
    }
}

fn read_capture_candidates<T>(
    candidates: &[crate::reward_capture::CapturedFrame],
    matched_rect: &std::sync::Mutex<Option<WindowRect>>,
    mut read: impl FnMut(&DynamicImage) -> Result<T, &'static str>,
) -> Result<T, &'static str> {
    let mut last_reason = "no Warframe window found";
    for candidate in candidates {
        match read(&candidate.image) {
            Ok(value) => {
                set_matched_rect(matched_rect, candidate.rect);
                return Ok(value);
            }
            Err(reason) => last_reason = reason,
        }
    }
    Err(last_reason)
}

/// Read the card titles out of a reward-screen image and admit each with [`resolve_card`].
///
/// Returns each card with the score it matched at. The score is published as the card's
/// confidence, and it is what makes the crop geometry testable: a box that clips the title still
/// lands on the right reward through the closed-set match, so a name-only assertion passes
/// against a misaligned crop and proves nothing.
///
/// How many cards there are is not knowable ahead of time. It is the squad size, and EE.log only
/// says so after the screen has already come and gone, so the layouts are simply tried. Each
/// wrong one costs a single crop, because the read stops at the first card that will not match.
///
/// Widest first, and that ordering is load-bearing: a two-card block sits exactly over a four-card
/// block's middle two cards, so a four-card screen reads perfectly clean as "two cards" and would
/// quietly lose half the rewards if two were tried first. A solo run is not tried at all: one card
/// sits where a three-card screen's middle card sits, and a single reward is not a choice worth
/// advising on anyway.
///
/// Split out from the capture so it can be exercised against a real labelled screen instead of
/// only against a live game.
pub fn read_cards(
    image: &Path,
    candidates: CardCandidates<'_>,
) -> Result<Vec<(String, f32)>, &'static str> {
    let frame = image::open(image).map_err(|_| "capture could not be decoded")?;
    read_cards_in(&frame, candidates)
}

/// The same read against an already-decoded frame, which is what the live path has. Screen
/// capture stays in memory.
pub fn read_cards_in(
    image: &DynamicImage,
    candidates: CardCandidates<'_>,
) -> Result<Vec<(String, f32)>, &'static str> {
    if candidates.pool.is_empty() && candidates.catalog.is_empty() {
        return Err("no reward candidates");
    }
    let (width, height) = image.dimensions();
    // Up to three layouts per poll rather than one, so a poll off the reward screen costs
    // three crops instead of one, about 200ms every two seconds. Narrow it by asking the log for
    // the squad size if that ever shows up in a profile.
    let widest = read_cards_at(image, width, height, MAX_CARDS, candidates);
    if widest.is_ok() {
        return widest.map_err(|(_, reason)| reason);
    }
    // Ordering alone does not settle the four-against-two ambiguity, because it is the same pixels
    // either way: "two cards" and "four cards whose outer two would not match" are indistinguishable
    // at the two positions they share. The four-card slot 0 is the tiebreak. Blank means there is
    // genuinely nothing out there and the block really is narrower; any text at all means a wider
    // screen with a pool gap, and publishing its middle two as the whole screen would be a confident
    // half-answer. That case fails closed, exactly as it did before there was anything to guess.
    let outside_the_block_is_empty = matches!(&widest, Err((0, BLANK_CARD)));
    for cards in (2..MAX_CARDS).rev() {
        // Dropping one card shifts the block half a pitch, so a layout two cards narrower is shifted
        // a whole pitch and its slots land exactly on the widest layout's. Those are the ambiguous
        // ones, and only those need the tiebreak.
        let shares_slots_with_the_widest = (MAX_CARDS - cards) % 2 == 0;
        if shares_slots_with_the_widest && !outside_the_block_is_empty {
            break;
        }
        if let Ok(read) = read_cards_at(image, width, height, cards, candidates) {
            return Ok(read);
        }
    }
    widest.map_err(|(_, reason)| reason)
}

const BLANK_CARD: &str = "a reward card read as blank";

/// The card's text did not identify a reward.
///
/// This exact string is the contract with `reward_recognition`, which treats it and the blank as
/// the two routine misses and warns immediately on anything else. A card that named nothing
/// because the read was ambiguous is still a routine miss, so it carries this string and not a
/// new one.
const POOL_MISS: &str = "reward card text did not match the relic pool";

/// Reads the `cards` title slots of one layout, stopping at the first that will not match. The
/// failing slot comes back with the reason because `read_cards` needs to know whether the *first*
/// slot was the one that failed, which is what tells a misplaced block apart from a pool gap.
fn read_cards_at(
    image: &DynamicImage,
    width: u32,
    height: u32,
    cards: usize,
    candidates: CardCandidates<'_>,
) -> Result<Vec<(String, f32)>, (usize, &'static str)> {
    let left = card_block_left(cards, width, height);
    let mut read = Vec::with_capacity(cards);
    for slot in 0..cards {
        let (text, crop) = read_region(
            image,
            (left + CARD_PITCH * slot as f32 * height as f32) as u32,
            (TITLE_TOP * height as f32) as u32,
            (CARD_WIDTH * height as f32) as u32,
            (TITLE_HEIGHT * height as f32) as u32,
        )
        .map_err(|reason| (slot, reason))?;
        let reading = resolve_card(&text, candidates);
        // Without the raw text a failed read is unattributable: reading the wrong place, reading a
        // screen that is not the reward screen, and reading a card whose name is not in the pool
        // all surface as the same error. The text alone is not enough either: a misplaced crop
        // yields clean-looking wrong words rather than obvious garbage, which is how the title box
        // stayed 10px too low for five live runs. Keep the pixels behind a poor read.
        #[cfg(debug_assertions)]
        let keep_crop = match &reading {
            CardReading::Named { score, .. } => *score < CROP_KEEP_BELOW,
            _ => true,
        };
        #[cfg(not(debug_assertions))]
        let keep_crop = false;
        log::debug!(
            "[DEBUG-card] cards={cards} slot={slot} raw={text:?} match={reading:?} crop={}",
            if keep_crop {
                crop.display().to_string()
            } else {
                "-".to_owned()
            }
        );
        if !keep_crop {
            let _ = std::fs::remove_file(&crop);
        }
        // Blank means no text, not no match: with an empty pool an unmatched card has no match
        // either, and taking it for blank would let `read_cards_in` read a four-card screen's
        // middle two as a whole two-card screen. A read that named nothing because it was
        // ambiguous is a pool miss, and a pool miss is routine.
        match reading {
            CardReading::Named { name, score, .. } => read.push((name, score)),
            unnamed => return Err((slot, unnamed_reason(&unnamed))),
        }
    }
    Ok(read)
}

/// Crop one region and OCR it. Returns the text and the crop, which the caller deletes. It is
/// kept only when the read was poor enough to be worth looking at.
///
/// The card title is near-white text laid over arbitrary card art, and handing tesseract that
/// greyscale crop directly makes it read the art: a dark helmet behind a word garbles it, and card
/// borders at the edge of the crop come back as leading `|`, `Fr` or `pA UY`. Isolating the text
/// from the art is what fixes both, and it is a two-step job. `-normalize` first, so the cutoff is
/// relative to the crop's own brightness rather than an absolute grey level. That is what makes
/// one constant work across card art, and it should also absorb another machine's gamma. Then
/// `-threshold` to drop everything dimmer than the text, and `-negate` because tesseract is trained
/// on dark-on-light.
///
/// 74% is the middle of a plateau, not a tuned peak, and the plateau was re-swept against this Rust
/// pipeline rather than inherited from the ImageMagick one it replaced. Over the eleven labelled
/// fixture cards: 66% and below garbles a card, 70% and 74% read every card exactly, 78% drops
/// `Caliban Prime Chassis Blueprint` to 0.96 and 82% drops `Bronco Prime Receiver` to 0.89. So the
/// usable band is 70-78% and 74% sits in it with room on both sides.
fn read_region(
    image: &DynamicImage,
    x: u32,
    y: u32,
    width: u32,
    height: u32,
) -> Result<(String, PathBuf), &'static str> {
    let crop = scratch_file("reward-crop", "png");
    prepare_crop(image, x, y, width, height)
        .save(&crop)
        .map_err(|_| "could not write the reward card crop")?;
    let text = ocr_crop(&crop)?;
    Ok((text, crop))
}

/// Crop, greyscale, normalize, threshold, invert and upscale one card title.
///
/// Split from the file handling so the pipeline can be driven from pixels in a test rather than
/// only through a temp file.
pub fn prepare_crop(source: &DynamicImage, x: u32, y: u32, width: u32, height: u32) -> GrayImage {
    let cropped = source.view(x, y, width, height).to_image();
    let grey = cropped
        .pixels()
        .map(|pixel| luma(pixel[0], pixel[1], pixel[2]))
        .collect::<Vec<_>>();
    let prepared = threshold_inverted(&normalize_contrast(&grey));
    let prepared = GrayImage::from_raw(width, height, prepared)
        .unwrap_or_else(|| GrayImage::new(width, height));
    // 300%, matching what `magick -resize` did: tesseract reads a 58px title band poorly and a
    // 174px one exactly. ImageMagick's default filter is Mitchell, which `image` does not offer, so
    // the replacement was swept over the eleven labelled fixture cards rather than guessed at:
    // Nearest reads `Burston Prime Stock` at 0.89 and Triangle at 0.94, while CatmullRom and
    // Lanczos3 both read every card exactly bar the wrapped screen's known speck at 0.954. Either
    // of the last two would do; CatmullRom is the cheaper kernel.
    image::imageops::resize(
        &prepared,
        width * 3,
        height * 3,
        image::imageops::FilterType::CatmullRom,
    )
}

/// ImageMagick 7's `-colorspace gray`: a Rec.709 weighted sum of the *gamma-encoded* bytes.
///
/// `image`'s own `to_luma8` is Rec.601 and weights red at 76 rather than 54. On near-white text
/// over dark card art that difference is large enough to move pixels across the threshold, so the
/// weighting is spelled out here rather than taken from the crate.
pub fn luma(red: u8, green: u8, blue: u8) -> u8 {
    let value = 0.212_656 * red as f32 + 0.715_158 * green as f32 + 0.072_186 * blue as f32;
    value.round().clamp(0.0, 255.0) as u8
}

/// ImageMagick's `-normalize`, which is `-contrast-stretch 2%x1%` rather than a plain min-max
/// stretch.
///
/// The clipping is what makes one threshold constant work across card art: it discards the darkest
/// 2% and brightest 1% of the histogram before stretching, so a stray specular highlight cannot pin
/// the top of the range and leave the actual text sitting well below the cutoff.
pub fn normalize_contrast(grey: &[u8]) -> Vec<u8> {
    if grey.is_empty() {
        return Vec::new();
    }
    let mut histogram = [0_u32; 256];
    for value in grey {
        histogram[*value as usize] += 1;
    }
    let total = grey.len() as f64;
    let black_clip = (total * 0.02) as u32;
    let white_clip = (total * 0.01) as u32;

    let mut seen = 0;
    let low = histogram
        .iter()
        .position(|count| {
            seen += count;
            seen > black_clip
        })
        .unwrap_or(0) as u8;
    let mut seen = 0;
    let high = histogram
        .iter()
        .rposition(|count| {
            seen += count;
            seen > white_clip
        })
        .unwrap_or(255) as u8;

    // A flat crop (a capture taken a moment too early is entirely black) has no range to
    // stretch, and dividing by it would panic on exactly that frame.
    if high <= low {
        return grey.to_vec();
    }
    let span = (high - low) as f32;
    grey.iter()
        .map(|value| (((*value).clamp(low, high) - low) as f32 * 255.0 / span).round() as u8)
        .collect()
}

/// `-threshold 74% -negate` in one pass: keep what is brighter than the cutoff, then invert,
/// because tesseract is trained on dark-on-light.
pub fn threshold_inverted(grey: &[u8]) -> Vec<u8> {
    // ImageMagick compares strictly against the scaled cutoff: at 74% of 255 that is 188.7, so 188
    // is background and 189 is text.
    let cutoff = 0.74 * 255.0;
    grey.iter()
        .map(|value| if (*value as f32) > cutoff { 0 } else { 255 })
        .collect()
}

/// The bundled Tesseract's file name, which is the whole of the platform difference.
pub const TESSERACT_EXECUTABLE: &str = if cfg!(windows) {
    "tesseract.exe"
} else {
    "tesseract"
};

/// Which Tesseract to run, given the app's resource directory.
///
/// Windows has no package manager to lean on and no player should have to install an OCR engine
/// before the overlay works, so the NSIS bundle ships one under `tesseract/` and this prefers it.
/// The fallback is not a nicety: a `cargo test` run has no resource directory at all, and every
/// Linux package still gets Tesseract from the distribution.
pub fn tesseract_program(resource_dir: &Path) -> PathBuf {
    let bundled = resource_dir.join("tesseract").join(TESSERACT_EXECUTABLE);
    if bundled.is_file() {
        return bundled;
    }
    PathBuf::from("tesseract")
}

/// Set once at startup from the resolved resource directory, because the OCR path is reached from
/// worker threads that have no `AppHandle` to ask.
static TESSERACT: std::sync::OnceLock<PathBuf> = std::sync::OnceLock::new();

/// Point the OCR path at the bundled engine. Called once from Tauri's `setup`; later calls lose,
/// which is what makes this safe to call from a test that only wants the default.
pub fn use_bundled_tesseract(resource_dir: &Path) {
    let _ = TESSERACT.set(tesseract_program(resource_dir));
}

/// OCR a crop that `read_region` has already isolated to text.
///
/// `--psm 11`, sparse text, rather than the obvious `--psm 6`, one uniform block. The title band
/// reserves room above the title for a second line, and on a one-line title that room is empty,
/// so anything the game draws up there arrives as a speck floating above the words. `psm 6` has to
/// call one of them "the block", and when it picks the speck it does not merely add noise, it
/// returns the speck *instead of the title*: a real 2026-07-28 crop reading `Dual Zoren Prime
/// Handle` came back as `"| @\nn |\n|"`. Every poll failed that way until the speck went, which cost
/// about nine seconds of a fifteen-second screen.
///
/// `psm 11` does not have to choose, since it reads every text region it finds. Swept over the twelve
/// labelled crops from four captured screens plus that live one, `psm 11` and `psm 12` read all
/// twelve; `psm 3`, `4` and `6` miss the speck case entirely, `psm 7` mangles wrapped titles, and
/// `psm 13` clips leading letters. `11` over `12` only because `12` adds orientation detection this
/// does not need. What it costs is a little leading punctuation, which `normalise` drops before the
/// match ever sees it.
#[cfg(windows)]
pub fn ocr_crop(image: &Path) -> Result<String, &'static str> {
    let image = image::open(image).map_err(|_| "could not read the reward crop")?;
    win_capture::recognize_text(&image.to_luma8())
        .map_err(|_| "Windows OCR is not available; add the English (US) language in Windows settings")
}

#[cfg(not(windows))]
pub fn ocr_crop(image: &Path) -> Result<String, &'static str> {
    run_tesseract(image, "11", None)
}


#[cfg(not(windows))]
fn run_tesseract(
    image: &Path,
    page_segmentation_mode: &str,
    whitelist: Option<&str>,
) -> Result<String, &'static str> {
    let program = TESSERACT
        .get()
        .cloned()
        .unwrap_or_else(|| "tesseract".into());
    let mut command = Command::new(&program);
    // A GUI parent otherwise opens a console for this console-subsystem child.
    // Reward polling can spawn three crops in quick succession (issue #12).
    #[cfg(windows)]
    command.creation_flags(0x0800_0000);
    // One recognition thread per spawn: tesseract's own OpenMP pooling oversubscribes the
    // machine when several crops are read side by side, and the kiosk poller does exactly that.
    command.env("OMP_THREAD_LIMIT", "1");
    // The bundled engine's `eng.traineddata` sits beside it, not in the install prefix it was
    // compiled with, so it has to be told where to look. `--tessdata-dir` rather than the
    // `TESSDATA_PREFIX` environment variable because setting one of those is `unsafe` since the
    // 2024 edition, and this crate forbids that.
    if let Some(directory) = program.parent().filter(|path| !path.as_os_str().is_empty()) {
        command.args([
            std::ffi::OsStr::new("--tessdata-dir"),
            tessdata_dir_arg(directory).as_os_str(),
        ]);
    }
    command
        .arg(image)
        .args(["-", "--psm", page_segmentation_mode]);
    if let Some(whitelist) = whitelist {
        command.args(["-c", &format!("tessedit_char_whitelist={whitelist}")]);
    }
    let text = command.output().map_err(|_| "tesseract is not available")?;
    Ok(String::from_utf8_lossy(&text.stdout).into_owned())
}


/// Compare on alphanumerics only. That is what lets a read of "2 X Forma Blueprint W\:" land on
/// "2X Forma Blueprint" instead of drifting to a different reward.
fn normalise(text: &str) -> String {
    text.chars()
        .filter(char::is_ascii_alphanumeric)
        .flat_map(char::to_lowercase)
        .collect()
}

/// How near-exact a read must be to speak for a whole card, as percentage integers rather than
/// scores. Admission in the matcher is [`within_band`] on an exact edit count, so no float
/// rounding can move a card across a threshold; `1.0 - edits/span` is computed only to be
/// reported, to the log and to the UI's confidence.
///
/// No f32 decides admission anywhere in this crate. The float scores exist to be reported, and
/// every threshold that names or refuses a reward is an integer edit budget.
///
/// The trusted band is what lets a fragment of a read name a card at all. Scoring fragments is
/// how a card is found under the specks Tesseract returns at `--psm 11`, but it cannot be done at
/// the pool's band: `blueprint` is a suffix of most rewards and alone scores 0.64 against `Forma
/// Blueprint`, so a mis-crop that recovers one generic word would resolve to a confident wrong
/// reward. Measured: `WOH DIGeil / Blueprint`, this file's own 2026-08-20 wrong-monitor read,
/// scored 0.56 and was rejected before fragments were scored, and 0.64 and accepted after. A
/// fragment has to be a near-exact match to speak.
const TRUSTED_EDITS_PERCENT: usize = 15;

/// How near-exact a read of a pool reward must be for the pool's nearest name to name it.
///
/// The pool is a couple of dozen rewards, so a garbled read still has one clear nearest name.
/// This is the band that decides whether the pool may name a card at all: 40% of the span in
/// edits, which is the old 0.6 score floor expressed as an exact edit count.
const POOL_EDITS_PERCENT: usize = 40;

/// How near-exact a read must be to name a reward from outside the squad's pool.
///
/// The pool is a couple of dozen rewards, so a garbled read still has one clear nearest name.
/// Outside it there are hundreds of near neighbours, every part of every Prime, so only a
/// near-exact read may name one.
const CATALOG_EDITS_PERCENT: usize = 10;

/// Whether `edits` sits within `percent` of `span`. Integer multiplication, so the answer is
/// exact whatever the score rounds to.
fn within_band(edits: usize, span: usize, percent: usize) -> bool {
    edits * 100 <= span * percent
}

/// The card's text split on blank lines, each group's own lines rejoined with a space.
///
/// Blank means whitespace-only rather than exactly `"\n\n"`: tesseract's stdout is passed through
/// `String::from_utf8_lossy` with no newline normalisation, so on Windows the separator is
/// `"\r\n\r\n"`, and a blank line that carries a stray space is common on a dark card. Splitting
/// on the literal `"\n\n"` left both shapes as a single group, which made this whole mechanism
/// silently inert exactly where it was most needed.
fn text_groups(text: &str) -> Vec<String> {
    let mut groups = Vec::new();
    let mut current: Vec<&str> = Vec::new();
    for line in text.lines() {
        let line = line.trim();
        if line.is_empty() {
            if !current.is_empty() {
                groups.push(current.join(" "));
                current.clear();
            }
        } else {
            current.push(line);
        }
    }
    if !current.is_empty() {
        groups.push(current.join(" "));
    }
    groups.retain(|group| !normalise(group).is_empty());
    groups
}

/// Where a named card came from: the squad's relic pool, or the reward catalogue behind it.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MatchSource {
    Pool,
    Catalog,
}

/// The nearest candidate to a piece of a card's text, and how far it was.
///
/// `edits` and `span` are exact counts, and they are what every admission decision is made on.
struct Nearest {
    name: String,
    /// The whole read or the fragment that supplied this score, normalized for comparison.
    read: String,
    edits: usize,
    /// The longer of the two names' lengths, and never zero, so the reported score cannot divide
    /// by zero on a card whose text and candidates are both empty.
    span: usize,
    /// Which list this name was taken from. The pool and the catalogue have different bands, and
    /// a catalogue name folded onto the pool's spelling is still a pool answer.
    source: MatchSource,
}

impl Nearest {
    /// The score the log and the UI's confidence see. Reported, never used to decide anything.
    fn score(&self) -> f32 {
        Self::score_of(self.edits, self.span)
    }

    fn score_of(edits: usize, span: usize) -> f32 {
        1.0 - edits as f32 / span as f32
    }

    fn within(&self, percent: usize) -> bool {
        within_band(self.edits, self.span, percent)
    }

    /// The band that decides whether this answer may name a card.
    fn band_percent(&self) -> usize {
        match self.source {
            MatchSource::Pool => POOL_EDITS_PERCENT,
            MatchSource::Catalog => CATALOG_EDITS_PERCENT,
        }
    }

    fn pair(self) -> (String, f32) {
        let score = self.score();
        (self.name, score)
    }
}

/// The nearest of `candidates` to `text`, or none when the text has nothing to compare.
fn nearest(text: &str, candidates: &[RewardCatalogEntry], source: MatchSource) -> Option<Nearest> {
    let read = normalise(text);
    if read.is_empty() {
        return None;
    }
    let read_length = read.chars().count();
    candidates
        .iter()
        .map(|candidate| {
            let known = normalise(&candidate.name);
            let edits = edit_distance(&read, &known);
            let span = read_length.max(known.chars().count()).max(1);
            (candidate, edits, span)
        })
        .max_by(|(_, left, left_span), (_, right, right_span)| {
            Nearest::score_of(*left, *left_span).total_cmp(&Nearest::score_of(*right, *right_span))
        })
        .map(|(candidate, edits, span)| Nearest {
            name: candidate.name.clone(),
            read,
            edits,
            span,
            source,
        })
}

/// The nearest of the pool to a card, scoring the whole read and then its fragments.
///
/// Two bands, because the two kinds of read carry different weight. The whole text is what the
/// card actually said, so it is taken as it comes; the pool's band is applied to the result by the
/// caller. The whole text resolves a wrapped name, where `Dual Zoren Prime` and `Blueprint` each
/// match nothing alone. A fragment is a guess about which part of the read is the name, so it only
/// counts at the trusted band: that is what recovers `Forma Blueprint` from under three specks of
/// noise (0.64 -> 1.0) without letting a lone `Blueprint` name a card it cannot identify.
///
/// Still a closed-set match: it returns the nearest of `candidates`, never "none of these", so the
/// bands are the only guard against a confident wrong answer. Which names a card may reach at
/// all is [`choose`]'s call.
fn pool_nearest(text: &str, candidates: &[RewardCatalogEntry]) -> Option<Nearest> {
    let whole = nearest(text, candidates, MatchSource::Pool);
    let groups = text_groups(text);
    let mut fragments = groups.clone();
    for start in 0..groups.len() {
        fragments.push(groups[start..].join(" "));
    }
    // Deduped on the normalised form, because `normalise` strips the separators that are the only
    // difference between a wrapped name and its rejoined groups. On raw text every such pair
    // scores twice. Seeding with the whole text drops the `start == 0` run, which normalises to
    // exactly it. That is to avoid a redundant pass over the pool, not to protect a band: the
    // whole text is scored above without a local band either way, and a duplicate of it can only
    // tie that score, never change the result whose score the caller checks against the pool's.
    let mut seen = vec![normalise(text)];
    let mut distinct = Vec::with_capacity(fragments.len());
    for fragment in fragments {
        let normalised = normalise(&fragment);
        if normalised.is_empty() || seen.contains(&normalised) {
            continue;
        }
        seen.push(normalised);
        distinct.push(fragment);
    }
    let best_fragment = distinct
        .iter()
        .filter_map(|fragment| nearest(fragment, candidates, MatchSource::Pool))
        .filter(|fragment| fragment.within(TRUSTED_EDITS_PERCENT))
        .max_by(|left, right| left.score().total_cmp(&right.score()));
    match (whole, best_fragment) {
        (Some(whole), Some(fragment)) => Some(if fragment.score() > whole.score() {
            fragment
        } else {
            whole
        }),
        (whole, fragment) => whole.or(fragment),
    }
}

/// The card's best match against the squad's pool, falling back to the reward catalogue.
///
/// A pool read inside the trusted band stands untouched, so `Forma Blueprint` still names the
/// pool's `2X Forma Blueprint` rather than the catalogue's `Forma Blueprint`. Below that the
/// catalogue's answer counts only inside the catalogue's own, tighter band, so it can name a card
/// the pool is missing but never redirect a fuzzy read. A relic WFCD lists with no rewards left
/// `Baza Prime Blueprint` out of a live pool, and its clean read was published as `Burston Prime
/// Blueprint`.
///
/// The catalogue is scored on the card's whole text, never on a fragment of it. It lists a
/// Warframe part's component beside its blueprint, so a wrapped `Lavos Prime Chassis Blueprint`
/// whose second line read badly would otherwise be named `Lavos Prime Chassis` from its first.
/// A catalogue answer the pool also lists under the relic table's spelling takes that spelling:
/// a garbled `Forma Blueprint` read still names what the relic drops, `2X Forma Blueprint`.
fn choose(text: &str, candidates: CardCandidates<'_>) -> Option<Nearest> {
    let pool = pool_nearest(text, candidates.pool);
    if pool
        .as_ref()
        .is_some_and(|nearest| nearest.within(TRUSTED_EDITS_PERCENT))
    {
        return pool;
    }
    let catalog = nearest(text, candidates.catalog, MatchSource::Catalog)
        .filter(|nearest| nearest.within(CATALOG_EDITS_PERCENT))
        .and_then(|nearest| {
            let mut spellings = candidates.pool.iter().filter(|entry| {
                warframe_acquisition::reward_name_matches(&nearest.name, &entry.name)
            });
            match spellings.next() {
                // A catalogue spelling without a count cannot pick between two squad drops.
                Some(first) if spellings.any(|entry| entry.name != first.name) => None,
                Some(entry) => Some(Nearest {
                    name: entry.name.clone(),
                    // The pool's spelling is what names the card, so it is a pool answer and is
                    // judged at the pool's band. The catalogue still supplied the match.
                    source: MatchSource::Pool,
                    ..nearest
                }),
                None => Some(nearest),
            }
        });
    match (pool, catalog) {
        (Some(pool), Some(catalog)) => Some(if catalog.score() > pool.score() {
            catalog
        } else {
            pool
        }),
        (pool, catalog) => pool.or(catalog),
    }
}

/// Why a card's read named no reward.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UnknownReason {
    /// The read lacked an item identifier or fell outside its source's edit budget.
    BelowFloor,
    /// Two distinct rewards plausibly explain the read.
    Ambiguous,
}

/// What a card's read resolved to.
#[derive(Clone, Debug, PartialEq)]
pub enum CardReading {
    /// The read named a reward, at the score it matched at.
    Named {
        name: String,
        score: f32,
        /// The exact edit count behind the score. Reported, never a threshold.
        edits: usize,
        source: MatchSource,
    },
    /// The read held no text at all.
    Blank,
    /// The read held text but named nothing.
    Unknown(UnknownReason),
}

/// Why a card that named nothing failed its slot.
///
/// Both unknown reasons carry the same string: the card's text did not identify a reward. The
/// recognition layer treats the pool miss as routine and any other reason as a capture failure,
/// so an ambiguous screen must not warn as though the capture were broken.
fn unnamed_reason(reading: &CardReading) -> &'static str {
    match reading {
        CardReading::Unknown(_) => POOL_MISS,
        CardReading::Blank => BLANK_CARD,
        // A named card never reaches here; the caller only asks about the ones that did not
        // name. The arm exists because the match has to be exhaustive.
        CardReading::Named { .. } => POOL_MISS,
    }
}

/// A stack count, Prime designation and component type say nothing about which item dropped.
fn generic_part_label(read: &str, name: &str) -> bool {
    let after_digits = read.trim_start_matches(|c: char| c.is_ascii_digit());
    let read = if after_digits.len() != read.len() {
        after_digits.strip_prefix('x').unwrap_or(read)
    } else {
        read
    };
    let part = read.strip_prefix("prime").unwrap_or(read);
    let part = part.strip_suffix("blueprint").unwrap_or(part);
    matches!(
        part,
        "" | "neuroptics"
            | "cerebrum"
            | "chassis"
            | "carapace"
            | "systems"
            | "harness"
            | "wings"
            | "barrel"
            | "receiver"
            | "stock"
            | "grip"
            | "upperlimb"
            | "lowerlimb"
            | "limb"
            | "string"
            | "blade"
            | "blades"
            | "head"
            | "handle"
            | "hilt"
            | "guard"
            | "disc"
            | "chain"
            | "gauntlet"
            | "boot"
            | "ornament"
            | "pouch"
            | "stars"
            | "link"
    ) || name.split_once(" Prime ").is_some_and(|(_, component)| {
        let component = component.strip_suffix(" Blueprint").unwrap_or(component);
        part.len() <= component.len()
            && component
                .bytes()
                .filter(u8::is_ascii_alphanumeric)
                .map(|byte| byte.to_ascii_lowercase())
                .eq(part.bytes())
    })
}

/// Pool fragments may identify a reward, but a catalogue rival must qualify on the whole card.
fn has_rival(winner: &Nearest, whole: &str, candidates: CardCandidates<'_>) -> bool {
    let winner_name = normalise(&winner.name);
    candidates
        .pool
        .iter()
        .map(|entry| (entry, MatchSource::Pool))
        .chain(
            candidates
                .catalog
                .iter()
                .map(|entry| (entry, MatchSource::Catalog)),
        )
        .any(|(entry, source)| {
            if entry.name == winner.name
                || (source != winner.source && same_reward(&winner.name, &entry.name))
            {
                return false;
            }
            let (read, band) = match source {
                MatchSource::Pool => (winner.read.as_str(), POOL_EDITS_PERCENT),
                MatchSource::Catalog => (whole, CATALOG_EDITS_PERCENT),
            };
            let rival = normalise(&entry.name);
            let span = read.len().max(rival.len());
            if !within_band(read.len().abs_diff(rival.len()), span, band) {
                return false;
            }
            let edits = edit_distance(read, &rival);
            if !within_band(edits, span, band) {
                return false;
            }
            edits == winner.edits
                || edits * winner.span == winner.edits * span
                || (within_band(edits, span, TRUSTED_EDITS_PERCENT)
                    && edit_distance(&winner_name, &rival) <= winner.edits + 1)
        })
}

/// Whether two names are the same reward under either spelling.
fn same_reward(left: &str, right: &str) -> bool {
    warframe_acquisition::reward_name_matches(left, right)
        || warframe_acquisition::reward_name_matches(right, left)
}

/// What a card's read resolves to: a named reward, a blank, or a reason it named nothing.
///
/// The scorer behind this answers with the nearest name whatever the read looks like, which is
/// what makes it useful and what makes it unsafe on its own: a read one edit from one reward and
/// two from its sibling scores well against the first and is published as it. This is where that
/// becomes a decision instead of a score.
///
/// The order is deliberate. A blank read is a blank card, not a pool miss, and the two are not the
/// same thing to the caller: a blank first slot means the block is narrower and a narrower layout
/// may be tried, while a pool miss means the text was there and the pool did not have it.
///
/// Admission is an integer edit budget throughout. The float score is computed only to be
/// reported, to the log and to the UI's confidence.
pub fn resolve_card(text: &str, candidates: CardCandidates<'_>) -> CardReading {
    let whole = normalise(text);
    if whole.is_empty() {
        return CardReading::Blank;
    }
    let Some(winner) = choose(text, candidates) else {
        return CardReading::Unknown(UnknownReason::BelowFloor);
    };
    if !winner.within(winner.band_percent()) || generic_part_label(&winner.read, &winner.name) {
        return CardReading::Unknown(UnknownReason::BelowFloor);
    }
    let score = winner.score();
    let edits = winner.edits;
    let source = winner.source;
    if edits != 0 && has_rival(&winner, &whole, candidates) {
        return CardReading::Unknown(UnknownReason::Ambiguous);
    }
    CardReading::Named {
        name: winner.name,
        score,
        edits,
        source,
    }
}

/// The best match for a card against the squad's pool, falling back to the reward catalogue.
/// See [`choose`] for what wins, and why.
pub fn best_card_match(text: &str, candidates: CardCandidates<'_>) -> Option<(String, f32)> {
    choose(text, candidates).map(Nearest::pair)
}

fn edit_distance(left: &str, right: &str) -> usize {
    let right = right.chars().collect::<Vec<_>>();
    let mut previous = (0..=right.len()).collect::<Vec<_>>();
    let mut current = vec![0; right.len() + 1];
    for (row, left_char) in left.chars().enumerate() {
        current[0] = row + 1;
        for (column, right_char) in right.iter().enumerate() {
            let substitution = previous[column] + usize::from(left_char != *right_char);
            current[column + 1] = substitution
                .min(previous[column + 1] + 1)
                .min(current[column] + 1);
        }
        std::mem::swap(&mut previous, &mut current);
    }
    previous[right.len()]
}

