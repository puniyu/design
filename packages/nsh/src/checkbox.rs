mod group;
use crate::{ChoiceToggle, toggle::Kind};
pub use group::checkbox_group;
pub fn checkbox(label: impl Into<String>) -> ChoiceToggle {
    ChoiceToggle::new(Kind::Checkbox, label)
}
