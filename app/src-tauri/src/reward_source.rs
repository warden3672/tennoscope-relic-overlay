use warframe_acquisition::RewardCatalogEntry;

/// What a card's text is matched against. The squad's relic pool is what makes a fuzzy read safe,
/// so a fuzzy read may only name a pool reward; the rest of the reward catalogue answers only a
/// near-exact read, which is how a card from a relic our data has no rewards for still gets named.
#[derive(Clone, Copy, Debug)]
pub struct CardCandidates<'a> {
    pub pool: &'a [RewardCatalogEntry],
    pub catalog: &'a [RewardCatalogEntry],
}

pub trait VisualRewardSource {
    /// The cards in screen order, each with the score its read matched at.
    fn choices(
        &mut self,
        candidates: CardCandidates<'_>,
    ) -> Result<Vec<(String, f32)>, &'static str>;
}
