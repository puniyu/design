use crate::{ChoiceToggle, toggle::Kind};
pub fn switch(label: impl Into<String>) -> ChoiceToggle {
    ChoiceToggle::new(Kind::Switch, label)
}
