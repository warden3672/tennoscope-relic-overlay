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


