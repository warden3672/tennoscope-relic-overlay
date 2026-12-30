//! Convert the mapped BGRA surface directly into an upright, tightly packed image.

#[derive(Clone, Copy)]
pub(crate) enum Rotation {
    Identity,
    Clockwise90,
    Clockwise180,
    Clockwise270,
}

const INVALID_GEOMETRY: &str = "DXGI returned invalid image geometry";

/// Consume exactly `height` rows of `width * 4` initialized BGRA pixel bytes.
/// Row borrows are used only during this call; the returned image owns its pixels.
pub(crate) fn decode_bgra<'a>(
    rows: impl Iterator<Item = &'a [u8]>,
    width: u32,
    height: u32,
    rotation: Rotation,
) -> Result<image::RgbaImage, &'static str> {
    if width == 0 || height == 0 {
        return Err(INVALID_GEOMETRY);
    }
    let w = usize::try_from(width).map_err(|_| INVALID_GEOMETRY)?;
    let h = usize::try_from(height).map_err(|_| INVALID_GEOMETRY)?;
    let row_bytes = w.checked_mul(4).ok_or(INVALID_GEOMETRY)?;
    let byte_len = row_bytes
        .checked_mul(h)
        .filter(|length| *length <= isize::MAX as usize)
        .ok_or(INVALID_GEOMETRY)?;
    // Consume source rows once and scatter directly into the sole RGBA allocation.
    // Choose the mapping outside the pixel loop; each closure is monomorphized.
    let mut pixels = vec![0; byte_len];
    let dimensions = match rotation {
        Rotation::Identity => {
            convert(rows, row_bytes, h, &mut pixels, |x, y| y * w + x)?;
            (width, height)
        }
        Rotation::Clockwise90 => {
            convert(rows, row_bytes, h, &mut pixels, |x, y| x * h + (h - 1 - y))?;
            (height, width)
        }
        Rotation::Clockwise180 => {
            convert(rows, row_bytes, h, &mut pixels, |x, y| {
                (h - 1 - y) * w + (w - 1 - x)
            })?;
            (width, height)
        }
        Rotation::Clockwise270 => {
            convert(rows, row_bytes, h, &mut pixels, |x, y| (w - 1 - x) * h + y)?;
            (height, width)
        }
    };
    image::RgbaImage::from_raw(dimensions.0, dimensions.1, pixels).ok_or(INVALID_GEOMETRY)
}

fn convert<'a>(
    mut rows: impl Iterator<Item = &'a [u8]>,
    row_bytes: usize,
    height: usize,
    pixels: &mut [u8],
    destination_at: impl Fn(usize, usize) -> usize,
) -> Result<(), &'static str> {
    for y in 0..height {
        let row = rows
            .next()
            .filter(|row| row.len() == row_bytes)
            .ok_or(INVALID_GEOMETRY)?;
        for (x, pixel) in row.chunks_exact(4).enumerate() {
            let at = destination_at(x, y) * 4;
            pixels[at..at + 4].copy_from_slice(&[pixel[2], pixel[1], pixel[0], pixel[3]]);
        }
    }
    if rows.next().is_some() {
        return Err(INVALID_GEOMETRY);
    }
    Ok(())
}

