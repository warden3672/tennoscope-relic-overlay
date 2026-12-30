#![forbid(unsafe_code)]

mod fake_session;

use std::path::Path;
use std::sync::Arc;

use local_store::{SnapshotMeta, SqliteStore, StoreError};
use serde::Serialize;
use thiserror::Error;
use warframe_acquisition::{
    AcquisitionError, AcquisitionFailure, AcquisitionResult, AcquisitionStage, CatalogIndex,
    CatalogLoadSource, DucatTable, Holdings, MarketPriceCache, MasteryEvidence, MasteryFacts,
    MasteryLedger, StageState,
};
use warframe_domain::{
    CatalogItem, Category, Collection, DomainError, InventoryEntry, InventorySnapshot,
    KioskMastery, MasteryMark, RewardAdvisor, RewardCandidate, RewardView,
};

#[derive(Debug, Error)]
pub enum AppError {
    #[error("local store operation failed: {0}")]
    Store(#[from] StoreError),
    #[error("invalid application fixture data: {0}")]
    Domain(#[from] DomainError),
    #[error("backend health message must not be blank")]
    BlankHealthMessage,
}

pub struct AppCore {
    store: SqliteStore,
    reward: RewardView,
    health: HealthView,
    ducats: Option<Arc<DucatTable>>,
    live: Option<MarketPriceCache>,
    pricing: Option<PricingProgress>,
    mastery_catalog: Option<Arc<CatalogIndex>>,
    mastery_facts: Option<MasteryFacts>,
    /// Whether the installed access mode reads the inventory. Companion and Overlay show a
    /// saved snapshot and the page calls every row a saved record, so the catalogue padding,
    /// which is a claim about the account as it stands, is only made under a mode that can
    /// stand behind it.
    reads_inventory: bool,
}

/// A snapshot of what mastery marks may say, taken once per overlay publish.
pub struct MasteryView {
    catalog: Option<Arc<CatalogIndex>>,
    holdings: Holdings,
    facts: Option<MasteryFacts>,
}

impl MasteryView {
    pub fn evidence(&self) -> MasteryEvidence {
        if self.facts.is_some() {
            MasteryEvidence::Live
        } else if !self.holdings.is_empty() {
            MasteryEvidence::Saved
        } else {
            MasteryEvidence::None
        }
    }

    /// The mark a reward name carries, or nothing when no catalogue is loaded or the name
    /// is not a mastery part.
    pub fn reward_mark(&self, reward_name: &str) -> Option<MasteryMark> {
        let catalog = self.catalog.as_deref()?;
        MasteryLedger::new(catalog, &self.holdings, self.facts.as_ref()).reward_mark(reward_name)
    }

    /// The strip a kiosk tile carries, or nothing without live facts or for mastered parts.
    pub fn kiosk_mastery(&self, part_name: &str) -> Option<KioskMastery> {
        let catalog = self.catalog.as_deref()?;
        MasteryLedger::new(catalog, &self.holdings, self.facts.as_ref()).kiosk_mastery(part_name)
    }
}

pub trait AcquisitionPort {
    fn refresh(&self) -> InventoryRefreshOutcome;
}

#[derive(Clone)]
pub enum InventoryRefreshOutcome {
    Success {
        result: AcquisitionResult,
        meta: SnapshotMeta,
        catalog_source: CatalogLoadSource,
        catalog_fetched_unix: u64,
    },
    AcquisitionFailed(AcquisitionFailure),
    CatalogFailed,
}

impl InventoryRefreshOutcome {
    pub fn success(
        result: AcquisitionResult,
        meta: SnapshotMeta,
        catalog_source: CatalogLoadSource,
        catalog_fetched_unix: u64,
    ) -> Self {
        Self::Success {
            result,
            meta,
            catalog_source,
            catalog_fetched_unix,
        }
    }
    pub fn acquisition_failed(failure: AcquisitionFailure) -> Self {
        Self::AcquisitionFailed(failure)
    }
    pub const fn catalog_failed() -> Self {
        Self::CatalogFailed
    }
}

impl AppCore {
    pub fn in_memory() -> Result<Self, AppError> {
        Self::from_store(SqliteStore::in_memory()?)
    }

    pub fn open(path: &Path) -> Result<Self, AppError> {
        Self::from_store(SqliteStore::open(path)?)
    }

    fn from_store(store: SqliteStore) -> Result<Self, AppError> {
        Ok(Self {
            store,
            reward: RewardAdvisor::advise(Vec::new()),
            health: HealthView::phase_one()?,
            ducats: None,
            live: None,
            pricing: None,
            mastery_catalog: None,
            mastery_facts: None,
            reads_inventory: false,
        })
    }

    /// The Prime recipe index, once the catalogue has loaded. Held like the price table:
    /// mastery marks join rewards against it on every overlay publish.
    pub fn set_mastery_catalog(&mut self, catalog: Arc<CatalogIndex>) {
        self.mastery_catalog = Some(catalog);
    }

    /// This run's inventory facts: affinity per item and pending foundry builds. A
    /// successful refresh sets them; losing inventory access clears them.
    pub fn set_mastery_facts(&mut self, facts: MasteryFacts) {
        self.mastery_facts = Some(facts);
    }

    pub fn clear_mastery_facts(&mut self) {
        self.mastery_facts = None;
    }

    /// Inventory-backed claims are withheld while the access mode is changing.
    pub fn set_reads_inventory(&mut self, reads_inventory: bool) {
        self.reads_inventory = reads_inventory;
    }

    /// A snapshot of what mastery marks may say, taken once per overlay publish. The
    /// collection loads once here so a reward and a kiosk tile never disagree mid-render.
    pub fn mastery_view(&self) -> Result<MasteryView, AppError> {
        let collection = self.store.load_collection()?;
        Ok(MasteryView {
            catalog: self.mastery_catalog.clone(),
            holdings: Holdings::from_entries(collection.entries()),
            facts: self.mastery_facts.clone(),
        })
    }

    /// The catalogue's ducat values, once the catalogue has loaded. Held like the price table and
    /// for the same reason: the values move with each new Prime Access, not between renders.
    pub fn set_collection_ducats(&mut self, ducats: Arc<DucatTable>) {
        self.ducats = Some(ducats);
    }

    /// The live price cache, shared with the reward overlay. Cheap to clone and entries expire on
    /// their own, so the collection reads whatever the player last asked warframe.market about,
    /// including anything a relic pool warmed during a mission.
    pub fn set_live_prices(&mut self, live: MarketPriceCache) {
        self.live = Some(live);
    }

    /// How far through a live pricing pass we are, or `None` when none is running.
    ///
    /// Published rather than inferred because the page refresh is the only thing that knows its
    /// own total, and the collection's worth figure moves the whole time it is running. A reader
    /// watching a number climb with nothing to explain it has been given a moving target, not a
    /// valuation.
    pub fn set_pricing_progress(&mut self, pricing: Option<PricingProgress>) {
        self.pricing = pricing;
    }

    /// The health rows as they stand, so a caller can read what a row already says before
    /// overwriting it with something less true.
    pub fn health(&self) -> &HealthView {
        &self.health
    }

    /// The stored collection, for a caller that has to join something against it.
    pub fn collection_for_reconciliation(&self) -> Result<Collection, AppError> {
        Ok(self.store.load_collection()?)
    }

    pub fn latest_snapshot_meta(&self) -> Result<Option<SnapshotMeta>, AppError> {
        Ok(self.store.latest_snapshot_meta()?)
    }

    fn replace_collection(
        &mut self,
        snapshot: &InventorySnapshot,
        meta: &SnapshotMeta,
    ) -> Result<(), AppError> {
        self.store.replace_collection(snapshot, meta)?;
        Ok(())
    }

    pub fn current_view(&self) -> Result<AppView, AppError> {
        let collection = self.store.load_collection()?;
        let snapshot = self.store.latest_snapshot_meta()?;
        let mastery = self.mastery_checklist(&collection, snapshot.is_some())?;
        let mut items = collection
            .entries()
            .map(|entry| {
                // Mastery is not ownership. An item at quantity 0 is not in the inventory
                // and must not carry a price or contribute to the collection's worth.
                // Ducats are the exception: they describe the item, not a sale the player
                // could make, and the number on a missing part is what tells the player
                // which relic reward to take.
                if entry.quantity == 0 {
                    return CollectionItemView::from(entry).with_ducats(self.ducats_for(entry));
                }
                CollectionItemView::priced(entry, None, false, false)
                    .with_ducats(self.ducats_for(entry))
            })
            .collect::<Vec<_>>();
        items.sort_by(|left, right| left.id.cmp(&right.id));
        let total_entries = items.len();
        let mut health = self.health.clone();
        health.database = BackendHealth::ready("SQLite database available", None)?;
        Ok(AppView {
            collection: CollectionView {
                items,
                total_entries,
                snapshot,
                pricing: self.pricing,
            },
            mastery,
            reward: self.reward.clone(),
            health,
        })
    }

    /// What is left to master, and how far along the account is, for the Mastery tab.
    ///
    /// The list is the catalogue's masterable equipment minus what the account has mastered:
    /// rows the store holds unmastered at any quantity (an item sold before it was ranked is
    /// still to do) and the catalogue's items the store has never seen. Mastered rows are
    /// progress whether or not they are still held, which is how the game's profile counts.
    /// Totals are the catalogue's masterable set per category, so a held row the catalogue
    /// cannot resolve is neither listed nor counted: the checklist is the catalogue's word,
    /// and the collection still shows the row.
    ///
    /// Only once an inventory has actually been read: before that "never mastered" would mean
    /// "unknown". And only under a mode that reads the inventory: Companion and Overlay present
    /// a saved snapshot, and a snapshot does not get to say what the account never held. Built
    /// at view time rather than stored, so a catalogue that reloads under the snapshot moves
    /// the list without rewriting the record of the account.
    fn mastery_checklist(
        &self,
        collection: &Collection,
        inventory_read: bool,
    ) -> Result<MasteryChecklistView, AppError> {
        const CATEGORIES: [Category; 4] = [
            Category::Frame,
            Category::Weapon,
            Category::Companion,
            Category::Vehicle,
        ];
        let Some(catalog) = self.mastery_catalog.as_deref() else {
            return Ok(MasteryChecklistView::unavailable());
        };
        if !(self.reads_inventory && inventory_read) {
            return Ok(MasteryChecklistView::unavailable());
        }
        let slot = |category: Category| CATEGORIES.iter().position(|known| *known == category);
        // (mastered, total) per category, in CATEGORIES order.
        let mut counts = [(0usize, 0usize); CATEGORIES.len()];
        let mut held = Vec::new();
        let mut items = Vec::new();
        for entry in collection.entries() {
            let path = entry.item.id.catalog_path();
            // Masterable implies an equipment category at parse time, so a `None` here is a row
            // the catalogue does not call masterable, not a gap to paper over.
            let Some(index) = catalog
                .resolve(path)
                .and_then(|metadata| metadata.category().filter(|_| metadata.masterable()))
                .and_then(slot)
            else {
                continue;
            };
            held.push(path);
            counts[index].1 += 1;
            if entry.mastered {
                counts[index].0 += 1;
            } else {
                items.push(CollectionItemView::from(entry));
            }
        }
        for entry in catalog.unowned_masterables(held.iter().copied())? {
            let index = slot(entry.item.category)
                .expect("unowned_masterables yields equipment categories only");
            counts[index].1 += 1;
            items.push(CollectionItemView::from(&entry));
        }
        items.sort_by(|left, right| left.id.cmp(&right.id));
        Ok(MasteryChecklistView {
            available: true,
            items,
            totals: CATEGORIES
                .iter()
                .zip(counts)
                .map(|(category, (mastered, total))| MasteryCategoryTotal {
                    category: *category,
                    mastered,
                    total,
                })
                .collect(),
        })
    }

    /// The catalogue's ducats for this entry, joined by path: the same route enrichment takes,
    /// so the " Blueprint" suffix that separates the two vocabularies never applies.
    fn ducats_for(&self, entry: &warframe_domain::InventoryEntry) -> Option<u32> {
        self.ducats
            .as_ref()
            .and_then(|table| table.get(entry.item.id.catalog_path()))
    }

    pub fn enrich_collection_from_catalog(
        &mut self,
        catalog: &CatalogIndex,
    ) -> Result<AppView, AppError> {
        let collection = self.store.load_collection()?;
        let entries = collection
            .entries()
            .map(|entry| {
                // By path, not by id: a ranked row's id carries its rank, and the catalogue has
                // never heard of it. Resolving on the raw id left every ranked mod holding the
                // decoder's fallback label and no artwork.
                let Some(metadata) = catalog.resolve(entry.item.id.catalog_path()) else {
                    return Ok(entry.clone());
                };
                let mut item = CatalogItem::new(
                    entry.item.id.clone(),
                    metadata.name(),
                    metadata.category().unwrap_or(entry.item.category),
                )?;
                if let Some(image_name) = metadata.image_name() {
                    item = item.with_image_name(image_name)?;
                }
                let enriched = InventoryEntry::new(item, entry.quantity)
                    .with_mastered(entry.mastered)
                    .with_equipped(entry.equipped);
                // Enrichment is about the card, not the copies. Dropping the rank here put both
                // rows of a mod back on one price.
                Ok(match entry.rank {
                    Some(rank) => enriched.with_rank(rank, entry.max_rank),
                    None => enriched,
                })
            })
            .collect::<Result<Vec<_>, DomainError>>()?;
        self.store
            .update_collection_metadata(&InventorySnapshot::coherent(entries)?)?;
        self.current_view()
    }

    pub fn apply_inventory_snapshot(
        &mut self,
        snapshot: InventorySnapshot,
        meta: SnapshotMeta,
    ) -> Result<AppView, AppError> {
        self.replace_collection(&snapshot, &meta)?;
        self.reward = RewardAdvisor::advise(Vec::new());
        self.health.game_reader = BackendHealth::inventory_sync(&meta)?;
        if !meta.is_fake() {
            self.health.reset_phase_one_integrations()?;
        }
        self.current_view()
    }

    pub fn apply_reward_candidates(
        &mut self,
        rewards: Vec<RewardCandidate>,
    ) -> Result<AppView, AppError> {
        self.reward = RewardAdvisor::advise(rewards);
        self.current_view()
    }

    pub fn load_fake_session(&mut self) -> Result<AppView, AppError> {
        let session = fake_session::build()?;
        self.apply_inventory_snapshot(session.snapshot, session.meta)?;
        self.health.capture = BackendHealth::degraded("Fake session; capture not connected")?;
        self.health.catalog = BackendHealth::degraded("Fake session; live catalog not connected")?;
        self.health.market = BackendHealth::degraded("Fake session; live market not connected")?;
        self.apply_reward_candidates(session.rewards)
    }

    pub fn finish_inventory_refresh(
        &mut self,
        attempt: Result<(AcquisitionResult, SnapshotMeta), AcquisitionFailure>,
        catalog: Option<(CatalogLoadSource, u64)>,
    ) -> Result<AppView, AppError> {
        match attempt {
            Ok((result, meta)) => {
                self.replace_collection(result.snapshot(), &meta)?;
                // The inventory did not change when the request failed, so a failed refresh
                // leaves the previous facts untouched.
                self.mastery_facts = Some(result.mastery_facts().clone());
                self.reward = RewardAdvisor::advise(Vec::new());
                self.health.game_reader = BackendHealth::inventory_sync(&meta)?;
                self.health.acquisition_stages = result
                    .health()
                    .stages()
                    .iter()
                    .copied()
                    .map(AcquisitionStageView::from)
                    .collect();
                self.health.catalog = match catalog {
                    // `FreshCache` cannot arrive here: the item catalog's `load` has no age
                    // check and reports only `Network` or `StaleCache`. It shares the ready row
                    // because a young cached generation would be current if it ever did.
                    Some((CatalogLoadSource::Network | CatalogLoadSource::FreshCache, fetched)) => {
                        BackendHealth::ready(
                            "Current WFCD catalog loaded",
                            Some(fetched.to_string()),
                        )?
                    }
                    Some((CatalogLoadSource::StaleCache, fetched)) => BackendHealth::new(
                        HealthState::Degraded,
                        "Using cached WFCD catalog",
                        Some(fetched.to_string()),
                    )?,
                    None => {
                        let last_success = self.health.catalog.last_success.clone();
                        BackendHealth::new(
                            HealthState::Degraded,
                            "Catalog status unavailable",
                            last_success,
                        )?
                    }
                };
            }
            Err(failure) => {
                let last_success = self.health.game_reader.last_success.clone();
                self.health.acquisition_stages = failure
                    .health()
                    .stages()
                    .iter()
                    .copied()
                    .map(AcquisitionStageView::from)
                    .collect();
                self.health.game_reader = match failure.error() {
                    AcquisitionError::GameNotRunning | AcquisitionError::LauncherRunning => {
                        BackendHealth::idle(failure.to_string(), last_success)?
                    }
                    _ => match failure.health().stages().first().map(|stage| stage.state()) {
                        Some(StageState::Degraded) => BackendHealth::new(
                            HealthState::Degraded,
                            failure.to_string(),
                            last_success,
                        )?,
                        _ => BackendHealth::new(
                            HealthState::Failed,
                            failure.to_string(),
                            last_success,
                        )?,
                    },
                };
            }
        }
        self.current_view()
    }

    pub fn refresh_from(&mut self, port: &dyn AcquisitionPort) -> Result<AppView, AppError> {
        match port.refresh() {
            InventoryRefreshOutcome::Success {
                result,
                meta,
                catalog_source,
                catalog_fetched_unix,
            } => self.finish_inventory_refresh(
                Ok((result, meta)),
                Some((catalog_source, catalog_fetched_unix)),
            ),
            InventoryRefreshOutcome::AcquisitionFailed(failure) => {
                self.finish_inventory_refresh(Err(failure), None)
            }
            InventoryRefreshOutcome::CatalogFailed => {
                self.record_catalog_failure("No valid WFCD catalog is available")
            }
        }
    }

    pub fn record_catalog_failure(
        &mut self,
        message: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let message = message.into();
        log::warn!("health: catalog failed: {message}");
        self.health.catalog = BackendHealth::failed(message)?;
        self.current_view()
    }

    pub fn record_log_monitor_failure(
        &mut self,
        message: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let message = message.into();
        // The monitor thread re-records this every poll; log only the transition into the state.
        if self.health.log_monitor.state() != HealthState::Failed {
            log::warn!("health: log monitor failed: {message}");
        }
        self.health.log_monitor = BackendHealth::failed(message)?;
        self.current_view()
    }

    pub fn record_log_monitor_degraded(
        &mut self,
        message: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let message = message.into();
        if self.health.log_monitor.state() != HealthState::Degraded {
            log::warn!("health: log monitor degraded: {message}");
        }
        let last_success = self.health.log_monitor.last_success.clone();
        self.health.log_monitor = BackendHealth::new(HealthState::Degraded, message, last_success)?;
        self.current_view()
    }

    pub fn record_log_monitor_idle(
        &mut self,
        message: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let message = message.into();
        if self.health.log_monitor.state() != HealthState::Idle {
            log::info!("health: log monitor idle: {message}");
        }
        let last_success = self.health.log_monitor.last_success.clone();
        self.health.log_monitor = BackendHealth::idle(message, last_success)?;
        self.current_view()
    }

    pub fn record_log_monitor_ready(&mut self) -> Result<AppView, AppError> {
        if self.health.log_monitor.state() != HealthState::Ready {
            log::info!("health: log monitor ready");
        }
        let last_success = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap_or_default()
            .as_secs()
            .to_string();
        self.health.log_monitor = BackendHealth::ready("EE.log monitor ready", Some(last_success))?;
        self.current_view()
    }

    pub fn record_game_process_ready(&mut self) -> Result<AppView, AppError> {
        log::info!("health: game process ready");
        let last_success = self.health.game_reader.last_success.clone();
        self.health.game_reader = BackendHealth::new(
            HealthState::Ready,
            "Warframe process connected",
            last_success,
        )?;
        // `acquisition_stages` only changes on a full acquisition attempt, not on every monitor
        // tick, so a transient "game not found" blip during startup (briefly classified as
        // GameDiscovery/Degraded, e.g. GameNotRunning or LauncherRunning) would otherwise sit
        // there forever once the process reconnects, since nothing else clears it. An unrelated
        // failure (say, AuthorizationNotFound while logged out) is real information and must
        // survive the process merely being seen again.
        if self
            .health
            .acquisition_stages
            .iter()
            .all(|stage| stage.stage == "game_discovery" && stage.state != HealthState::Ready)
        {
            self.health.acquisition_stages.clear();
        }
        self.current_view()
    }

    pub fn record_capture_ready(
        &mut self,
        observed_at: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let observed_at = observed_at.into();
        log::info!("health: capture ready at {observed_at}");
        self.health.capture =
            BackendHealth::ready("Reward screen observer ready", Some(observed_at))?;
        self.current_view()
    }

    pub fn record_capture_source_ready(
        &mut self,
        source: &str,
        elapsed_ms: u128,
        observed_at: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let observed_at = observed_at.into();
        let source = if source.eq_ignore_ascii_case("memory") {
            "Memory"
        } else {
            "OCR"
        };
        log::info!("health: capture ready at {source} ({elapsed_ms} ms) by {observed_at}");
        self.health.capture = BackendHealth::ready(
            format!("{source} reward observer ready ({elapsed_ms} ms)"),
            Some(observed_at),
        )?;
        self.current_view()
    }

    /// Live prices arrived for at least one card. Until this fires the overlay shows an em dash
    /// rather than a zero, so the panel never implies an item is worthless when it is just unpriced.
    pub fn record_market_ready(
        &mut self,
        priced: usize,
        observed_at: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let observed_at = observed_at.into();
        log::info!("health: market ready, {priced} priced, at {observed_at}");
        self.health.market = BackendHealth::ready(
            format!("warframe.market pricing ready ({priced} priced)"),
            Some(observed_at),
        )?;
        self.current_view()
    }

    pub fn record_market_degraded(
        &mut self,
        message: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let message = message.into();
        log::warn!("health: market degraded: {message}");
        let last_success = self.health.market.last_success.clone();
        self.health.market = BackendHealth::new(HealthState::Degraded, message, last_success)?;
        self.current_view()
    }

    pub fn record_capture_degraded(
        &mut self,
        message: impl Into<String>,
    ) -> Result<AppView, AppError> {
        let message = message.into();
        log::warn!("health: capture degraded: {message}");
        let last_success = self.health.capture.last_success.clone();
        self.health.capture = BackendHealth::new(HealthState::Degraded, message, last_success)?;
        self.current_view()
    }
}

#[derive(Clone, Debug, Serialize)]
pub struct AppView {
    collection: CollectionView,
    mastery: MasteryChecklistView,
    reward: RewardView,
    health: HealthView,
}

impl AppView {
    pub fn collection(&self) -> &CollectionView {
        &self.collection
    }

    pub fn mastery(&self) -> &MasteryChecklistView {
        &self.mastery
    }

    pub fn reward(&self) -> &RewardView {
        &self.reward
    }

    pub fn health(&self) -> &HealthView {
        &self.health
    }

}

#[derive(Clone, Debug, Serialize)]
pub struct CollectionView {
    items: Vec<CollectionItemView>,
    total_entries: usize,
    snapshot: Option<SnapshotMeta>,
    /// A live pricing pass in flight: the player asked about the page in front of them.
    pricing: Option<PricingProgress>,
}

/// What is left to master, and how far along the account is. `available` is false until an
/// inventory has been read under a mode that reads it and the catalogue has loaded; the page
/// says so instead of showing an empty list that would mean "unknown".
#[derive(Clone, Debug, Serialize)]
pub struct MasteryChecklistView {
    available: bool,
    items: Vec<CollectionItemView>,
    totals: Vec<MasteryCategoryTotal>,
}

impl MasteryChecklistView {
    fn unavailable() -> Self {
        Self {
            available: false,
            items: Vec::new(),
            totals: Vec::new(),
        }
    }

    pub fn available(&self) -> bool {
        self.available
    }

    pub fn items(&self) -> &[CollectionItemView] {
        &self.items
    }

    pub fn totals(&self) -> &[MasteryCategoryTotal] {
        &self.totals
    }
}

/// Mastered and total for one equipment category, counted the way the game's profile counts:
/// an item mastered and since sold is still mastered.
#[derive(Clone, Debug, Eq, PartialEq, Serialize)]
pub struct MasteryCategoryTotal {
    pub category: Category,
    pub mastered: usize,
    pub total: usize,
}

/// How far a live pricing pass has got. One statement for the whole page, whoever asked for it:
/// the requests come out of one shared budget, so two counters would describe one queue twice.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Serialize)]
pub struct PricingProgress {
    pub done: usize,
    pub total: usize,
}

impl CollectionView {
    pub fn items(&self) -> &[CollectionItemView] {
        &self.items
    }

    pub fn total_entries(&self) -> usize {
        self.total_entries
    }

    pub fn snapshot(&self) -> Option<&SnapshotMeta> {
        self.snapshot.as_ref()
    }

    pub fn pricing(&self) -> Option<PricingProgress> {
        self.pricing
    }
}

#[derive(Clone, Debug, Serialize)]
pub struct CollectionItemView {
    id: String,
    name: String,
    category: Category,
    quantity: u32,
    mastered: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    image_url: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    platinum: Option<u32>,
    /// The maxed quote for a copy stopped part-way up. Present only with `platinum`, and only when
    /// the market prices the two ends of the range but nothing between them.
    #[serde(skip_serializing_if = "Option::is_none")]
    platinum_ceiling: Option<u32>,
    /// Baro Ki'Teer's price for this item, from the catalogue rather than the market. Absent for
    /// anything that holds no ducats and while the catalogue has not loaded; present at quantity 0,
    /// because it describes the item rather than a sale.
    #[serde(skip_serializing_if = "Option::is_none")]
    ducats: Option<u32>,
    /// The rank these copies carry, absent for the unranked stack and for anything that cannot be
    /// ranked at all.
    #[serde(skip_serializing_if = "Option::is_none")]
    rank: Option<u32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    max_rank: Option<u32>,
    /// Copies installed in a build, absent when the inventory read did not establish it.
    #[serde(skip_serializing_if = "Option::is_none")]
    equipped: Option<u32>,
    live: bool,
    /// Whether warframe.market can be asked about this item at all.
    priceable: bool,
    /// How many of these the market completes in a month. Absent when nobody traded one today,
    /// which for a holding means the same as none.
    #[serde(skip_serializing_if = "Option::is_none")]
    monthly_trades: Option<u32>,
}

impl CollectionItemView {
    pub fn id(&self) -> &str {
        &self.id
    }

    pub fn name(&self) -> &str {
        &self.name
    }

    pub fn category(&self) -> Category {
        self.category
    }

    pub fn quantity(&self) -> u32 {
        self.quantity
    }

    pub fn mastered(&self) -> bool {
        self.mastered
    }

    pub fn image_url(&self) -> Option<&str> {
        self.image_url.as_deref()
    }

    pub fn platinum(&self) -> Option<u32> {
        self.platinum
    }

    /// The top of the range for a part-ranked copy the market brackets but never quotes.
    pub fn platinum_ceiling(&self) -> Option<u32> {
        self.platinum_ceiling
    }

    /// Baro's price for this item, where the catalogue publishes one.
    pub fn ducats(&self) -> Option<u32> {
        self.ducats
    }

    pub fn rank(&self) -> Option<u32> {
        self.rank
    }

    pub fn max_rank(&self) -> Option<u32> {
        self.max_rank
    }

    pub fn equipped(&self) -> Option<u32> {
        self.equipped
    }

    /// Whether this price came from warframe.market just now, rather than from the daily dump.
    pub fn live(&self) -> bool {
        self.live
    }

    /// Whether warframe.market has a listing this item's name resolves to. Not the same as having
    /// a price: a relic no dump in the last month has traded is priceable and shows a dash.
    pub fn priceable(&self) -> bool {
        self.priceable
    }

    /// The market's appetite for these, over a month. The other half of what a stack is worth: a
    /// correct 2p unit price on 182 copies is still not 364p if the game trades two a month.
    pub fn monthly_trades(&self) -> Option<u32> {
        self.monthly_trades
    }

    fn priced(
        entry: &warframe_domain::InventoryEntry,
        platinum: Option<u32>,
        live: bool,
        priceable: bool,
    ) -> Self {
        Self {
            platinum,
            live,
            priceable,
            ..Self::from(entry)
        }
    }



    fn with_ducats(mut self, ducats: Option<u32>) -> Self {
        self.ducats = ducats;
        self
    }
}

impl From<&warframe_domain::InventoryEntry> for CollectionItemView {
    fn from(entry: &warframe_domain::InventoryEntry) -> Self {
        Self {
            id: entry.item.id.as_str().to_owned(),
            name: entry.item.name.clone(),
            category: entry.item.category,
            quantity: entry.quantity,
            mastered: entry.mastered,
            image_url: None,
            platinum: None,
            platinum_ceiling: None,
            ducats: None,
            rank: entry.rank,
            max_rank: entry.max_rank,
            equipped: entry.equipped,
            live: false,
            priceable: false,
            monthly_trades: None,
        }
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq, Serialize)]
#[serde(rename_all = "snake_case")]
pub enum HealthState {
    Ready,
    /// Enabled, unimpaired, and with nothing to do yet.
    ///
    /// Distinct from `Ready` on purpose. The reward observer spawns `xwininfo` and `tesseract`,
    /// and it starts spawning them once a relic baseline reaches the log, which arrives minutes
    /// before any reward screen does. So there is a real window in which the observer is working
    /// and has produced nothing yet, and calling that green would be a guess.
    /// Distinct from `Degraded` because nothing is wrong: reporting "waiting for work" as
    /// a fault trains the reader to ignore the colour that means a real fault.
    Idle,
    Degraded,
    Failed,
}

#[derive(Clone, Debug, Serialize)]
pub struct BackendHealth {
    state: HealthState,
    message: String,
    last_success: Option<String>,
}

impl BackendHealth {
    pub fn new(
        state: HealthState,
        message: impl Into<String>,
        last_success: Option<String>,
    ) -> Result<Self, AppError> {
        let message = message.into();
        if message.trim().is_empty() {
            return Err(AppError::BlankHealthMessage);
        }
        Ok(Self {
            state,
            message,
            last_success,
        })
    }

    pub fn ready(
        message: impl Into<String>,
        last_success: Option<String>,
    ) -> Result<Self, AppError> {
        Self::new(HealthState::Ready, message, last_success)
    }

    pub fn idle(
        message: impl Into<String>,
        last_success: Option<String>,
    ) -> Result<Self, AppError> {
        Self::new(HealthState::Idle, message, last_success)
    }

    pub fn degraded(message: impl Into<String>) -> Result<Self, AppError> {
        Self::new(HealthState::Degraded, message, None)
    }

    pub fn failed(message: impl Into<String>) -> Result<Self, AppError> {
        Self::new(HealthState::Failed, message, None)
    }

    fn inventory_sync(meta: &SnapshotMeta) -> Result<Self, AppError> {
        let message = if meta.is_fake() {
            "Deterministic fake inventory loaded".to_owned()
        } else {
            format!("Inventory synchronized from {}", meta.source())
        };
        Self::ready(message, Some(meta.observed_at().unix_seconds().to_string()))
    }

    pub fn state(&self) -> HealthState {
        self.state
    }

    pub fn message(&self) -> &str {
        &self.message
    }

    pub fn last_success(&self) -> Option<&str> {
        self.last_success.as_deref()
    }
}

#[derive(Clone, Debug, Serialize)]
pub struct HealthView {
    game_reader: BackendHealth,
    log_monitor: BackendHealth,
    capture: BackendHealth,
    catalog: BackendHealth,
    market: BackendHealth,
    database: BackendHealth,
    acquisition_stages: Vec<AcquisitionStageView>,
}

impl HealthView {
    fn phase_one() -> Result<Self, AppError> {
        Ok(Self {
            game_reader: BackendHealth::idle("Warframe is not running", None)?,
            log_monitor: BackendHealth::idle("Waiting for Warframe", None)?,
            capture: BackendHealth::idle("OCR reward observer idle; no reward screen yet", None)?,
            catalog: BackendHealth::idle("Item catalog has not loaded yet", None)?,
            market: BackendHealth::idle(
                "warframe.market pricing idle; nothing to price yet",
                None,
            )?,
            database: BackendHealth::ready("SQLite database available", None)?,
            acquisition_stages: Vec::new(),
        })
    }

    fn reset_phase_one_integrations(&mut self) -> Result<(), AppError> {
        self.capture = BackendHealth::idle(
            "OCR reward observer idle; no reward screen yet",
            self.capture.last_success.clone(),
        )?;
        self.catalog = BackendHealth::idle("Item catalog has not loaded yet", None)?;
        self.market = BackendHealth::idle(
            "warframe.market pricing idle; nothing to price yet",
            self.market.last_success.clone(),
        )?;
        Ok(())
    }

    pub fn game_reader(&self) -> &BackendHealth {
        &self.game_reader
    }

    pub fn log_monitor(&self) -> &BackendHealth {
        &self.log_monitor
    }

    pub fn capture(&self) -> &BackendHealth {
        &self.capture
    }

    pub fn catalog(&self) -> &BackendHealth {
        &self.catalog
    }

    pub fn market(&self) -> &BackendHealth {
        &self.market
    }


    pub fn database(&self) -> &BackendHealth {
        &self.database
    }

    pub fn acquisition_stages(&self) -> &[AcquisitionStageView] {
        &self.acquisition_stages
    }

}

#[derive(Clone, Debug, Serialize)]
pub struct AcquisitionStageView {
    stage: &'static str,
    state: HealthState,
    message: String,
}

impl AcquisitionStageView {
    pub fn state(&self) -> HealthState {
        self.state
    }
}

impl From<warframe_acquisition::StageHealth> for AcquisitionStageView {
    fn from(value: warframe_acquisition::StageHealth) -> Self {
        let stage = match value.stage() {
            AcquisitionStage::GameDiscovery => "game_discovery",
            AcquisitionStage::MemoryPermission => "memory_permission",
            AcquisitionStage::AuthorizationDiscovery => "authorization_discovery",
            AcquisitionStage::EndpointFetch => "endpoint_fetch",
            AcquisitionStage::SchemaValidation => "schema_validation",
        };
        let state = match value.state() {
            StageState::Ready => HealthState::Ready,
            StageState::Idle => HealthState::Idle,
            StageState::Degraded => HealthState::Degraded,
            StageState::Failed => HealthState::Failed,
        };
        Self {
            stage,
            state,
            message: value.diagnostic().to_string(),
        }
    }
}

