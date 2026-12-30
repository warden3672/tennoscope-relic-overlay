//! Borrow only initialized BGRA pixel bytes from each row of a live mapping.

/// Return one exact pixel slice per row, tied to the mapping owner's borrow.
/// Neither inter-row padding nor trailing padding is ever borrowed as bytes.
///
/// # Safety
///
/// If the pointer and layout pass validation, `data` must originate from one
/// allocation covering `(height - 1) * pitch + width * 4` bytes. Each row's first
/// `width * 4` bytes must be initialized. The allocation must remain live and those
/// pixel bytes immutable for the entire borrow of `owner`, including all returned
/// row slices. Padding may be uninitialized, and final-row padding may be absent.
/// The caller must ensure `owner` actually controls that memory's lifetime.
pub(crate) unsafe fn bgra_rows<'a, T: ?Sized>(
    _owner: &'a T,
    data: *const u8,
    width: u32,
    height: u32,
    pitch: usize,
) -> Result<impl Iterator<Item = &'a [u8]> + 'a, &'static str> {
    let invalid = "Invalid mapped desktop buffer";
    let width = usize::try_from(width).map_err(|_| invalid)?;
    let height = usize::try_from(height).map_err(|_| invalid)?;
    let row_bytes = width.checked_mul(4).ok_or(invalid)?;
    if width == 0 || height == 0 || pitch < row_bytes || data.is_null() {
        return Err(invalid);
    }
    let length = (height - 1)
        .checked_mul(pitch)
        .and_then(|offset| offset.checked_add(row_bytes))
        .filter(|length| *length <= isize::MAX as usize)
        .ok_or(invalid)?;
    if data.addr().checked_add(length).is_none() {
        return Err(invalid);
    }
    Ok((0..height).map(move |row| {
        // SAFETY: validated arithmetic keeps this row inside the single mapped
        // allocation supplied by the caller. u8 has alignment 1; the pointer is
        // non-null, the slice is <= isize::MAX, and its address cannot wrap.
        // Only initialized pixels are included, never the intervening padding.
        // The caller keeps pixels live and immutable for the owner's borrow.
        unsafe { std::slice::from_raw_parts(data.add(row * pitch), row_bytes) }
    }))
}

