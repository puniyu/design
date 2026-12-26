#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Shadow {
    pub offset_y: f32,
    pub blur: f32,
    pub opacity_percent: u8,
}
pub const MD: Shadow = Shadow {
    offset_y: 4.0,
    blur: 12.0,
    opacity_percent: 12,
};
pub const LG: Shadow = Shadow {
    offset_y: 12.0,
    blur: 32.0,
    opacity_percent: 18,
};
