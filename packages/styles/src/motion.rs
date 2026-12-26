#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Transition {
    pub duration_ms: u32,
    pub easing: [f32; 4],
}
pub const INSTANT: Transition = Transition {
    duration_ms: 0,
    easing: [0.0, 0.0, 1.0, 1.0],
};
pub const NORMAL: Transition = Transition {
    duration_ms: 180,
    easing: [0.4, 0.0, 0.2, 1.0],
};
pub const FAST: Transition = Transition {
    duration_ms: 120,
    easing: [0.2, 0.0, 0.0, 1.0],
};
pub const OVERLAY: Transition = Transition {
    duration_ms: 240,
    easing: [0.4, 0.0, 0.2, 1.0],
};
