#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ColorPair {
    pub light: u32,
    pub dark: u32,
}

pub mod color;
pub mod font;
pub mod icon;
pub mod motion;
pub mod radius;
pub mod shadow;
pub mod size;
pub mod spacing;

pub mod layer {
    pub const CONTENT: u8 = 0;
    pub const STICKY: u8 = 10;
    pub const MENU: u8 = 20;
    pub const TOOLTIP: u8 = 30;
    pub const MASK: u8 = 40;
    pub const MODAL: u8 = 50;
}
