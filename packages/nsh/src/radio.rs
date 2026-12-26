pub(crate) mod group;
use crate::{ChoiceToggle, toggle::Kind};
pub use group::radio_group;
pub fn radio(label: impl Into<String>) -> ChoiceToggle {
    ChoiceToggle::new(Kind::Radio, label)
}
