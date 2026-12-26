use crate::paint;
use nsh_core::prelude::*;
use puniyu_styles::{color::BORDER, font};

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum DividerOrientation {
    #[default]
    Horizontal,
    Vertical,
}
pub struct Divider(DividerOrientation);
pub fn divider() -> Divider {
    Divider(DividerOrientation::Horizontal)
}
impl Divider {
    pub fn orientation(mut self, orientation: DividerOrientation) -> Self {
        self.0 = orientation;
        self
    }
}
impl IntoElement for Divider {
    fn into_element(self) -> AnyElement {
        let line = view().bg(paint(BORDER)).flex_shrink_0();
        match self.0 {
            DividerOrientation::Horizontal => line.w_full().h(px(1.)),
            DividerOrientation::Vertical => line.h(px(font::BODY.size)).w(px(1.)),
        }
        .into_element()
    }
}
