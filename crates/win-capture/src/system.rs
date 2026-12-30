//! Windows process listing and built-in text recognition.
use windows::Globalization::Language;
use windows::Graphics::Imaging::{BitmapPixelFormat, SoftwareBitmap};
use windows::Media::Ocr::OcrEngine;
use windows::Storage::Streams::DataWriter;
use windows::Win32::Foundation::{CloseHandle, FILETIME};
use windows::Win32::System::Diagnostics::ToolHelp::{
    CreateToolhelp32Snapshot, PROCESSENTRY32W, Process32FirstW, Process32NextW, TH32CS_SNAPPROCESS,
};
use windows::Win32::System::Threading::{
    GetProcessTimes, OpenProcess, PROCESS_QUERY_LIMITED_INFORMATION,
};
use windows::core::HSTRING;

/// `(pid, start time)` of every process with this image name. Never opens one for memory access.
pub fn find_processes(name: &str) -> windows::core::Result<Vec<(u32, u64)>> {
    let mut found = Vec::new();
    // SAFETY: the snapshot and process handles are used only here and closed here; every
    // pointer passed refers to a live local of the size the API is told.
    unsafe {
        let snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0)?;
        let mut entry = PROCESSENTRY32W {
            dwSize: size_of::<PROCESSENTRY32W>() as u32,
            ..Default::default()
        };
        let mut next = Process32FirstW(snapshot, &mut entry);
        while next.is_ok() {
            let length = entry.szExeFile.iter().position(|&c| c == 0).unwrap_or(0);
            if String::from_utf16_lossy(&entry.szExeFile[..length]).eq_ignore_ascii_case(name) {
                let pid = entry.th32ProcessID;
                let mut started = 0;
                if let Ok(process) = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, false, pid) {
                    let mut times = [FILETIME::default(); 4];
                    let [created, exited, kernel, user] = &mut times;
                    if GetProcessTimes(process, created, exited, kernel, user).is_ok() {
                        started = (u64::from(created.dwHighDateTime) << 32)
                            | u64::from(created.dwLowDateTime);
                    }
                    let _ = CloseHandle(process);
                }
                found.push((pid, started));
            }
            next = Process32NextW(snapshot, &mut entry);
        }
        let _ = CloseHandle(snapshot);
    }
    Ok(found)
}

/// Read English text from a greyscale image with the OCR built into Windows.
pub fn recognize_text(image: &image::GrayImage) -> windows::core::Result<String> {
    // The engine rejects very small images, so pad with white.
    let width = image.width().max(64);
    let height = image.height().max(64);
    let mut bgra = vec![255u8; (width * height * 4) as usize];
    for (x, y, pixel) in image.enumerate_pixels() {
        let at = ((y * width + x) * 4) as usize;
        bgra[at..at + 3].fill(pixel.0[0]);
    }
    let writer = DataWriter::new()?;
    writer.WriteBytes(&bgra)?;
    let bitmap = SoftwareBitmap::CreateCopyFromBuffer(
        &writer.DetachBuffer()?,
        BitmapPixelFormat::Bgra8,
        width as i32,
        height as i32,
    )?;
    let language = Language::CreateLanguage(&HSTRING::from("en-US"))?;
    let engine = OcrEngine::TryCreateFromLanguage(&language)?;
    let mut text = String::new();
    for line in engine.RecognizeAsync(&bitmap)?.join()?.Lines()? {
        text.push_str(&line.Text()?.to_string());
        text.push('\n');
    }
    Ok(text)
}
