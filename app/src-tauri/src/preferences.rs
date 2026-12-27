use std::path::Path;

use serde::{Deserialize, Serialize};

/// Overlay preferences the backend owns, so the overlays never read browser storage for them.
#[derive(Clone, Copy, Debug, Deserialize, Eq, PartialEq, Serialize)]
pub struct Preferences {
    #[serde(default = "marks_on")]
    pub mastery_marks: bool,
}

fn marks_on() -> bool {
    true
}

impl Default for Preferences {
    fn default() -> Self {
        Self {
            mastery_marks: true,
        }
    }
}

/// A missing, unreadable, or corrupt file reads as marks on. The marks are the default
/// experience, and a broken file must not silently turn a feature off.
pub fn load_preferences(path: &Path) -> Preferences {
    std::fs::read(path)
        .ok()
        .and_then(|bytes| serde_json::from_slice(&bytes).ok())
        .unwrap_or_default()
}


#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_missing_or_corrupt_file_reads_as_marks_on() {
        let dir = tempfile::tempdir().expect("temp dir");
        let path = dir.path().join("tennoscope-preferences.json");
        assert!(load_preferences(&path).mastery_marks);
        std::fs::write(&path, b"{not json").unwrap();
        assert!(load_preferences(&path).mastery_marks);
        std::fs::write(&path, b"{}").unwrap();
        assert!(
            load_preferences(&path).mastery_marks,
            "a missing key keeps the default"
        );
    }


}
