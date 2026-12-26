use crate::{Dialog, dialog};
use nsh_core::prelude::*;

#[derive(Clone, Copy, Default, PartialEq, Eq, Debug)]
pub enum DrawerSide {
    Left,
    #[default]
    Right,
    Top,
    Bottom,
}

pub type Drawer = Dialog;
pub fn drawer(open: Signal<bool>, title: impl Into<String>) -> Drawer {
    dialog(open, title).side(DrawerSide::Right)
}
