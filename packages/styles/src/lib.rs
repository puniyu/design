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
