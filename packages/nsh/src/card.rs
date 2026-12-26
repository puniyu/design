use crate::paint;
use crate::theme::body;
use nsh_core::prelude::*;
use puniyu_styles::{color::*, radius, spacing};

pub struct Card {
    header: Option<AnyElement>,
    content: AnyElement,
    footer: Option<AnyElement>,
}
pub fn card(content: impl IntoElement) -> Card {
    Card {
        content: content.into_element(),
        header: None,
        footer: None,
    }
}
impl Card {
    pub fn header(mut self, header: impl IntoElement) -> Self {
        self.header = Some(header.into_element());
        self
    }
    pub fn footer(mut self, footer: impl IntoElement) -> Self {
        self.footer = Some(footer.into_element());
        self
    }
}
impl IntoElement for Card {
    fn into_element(self) -> AnyElement {
        let mut frame = body()
            .w_full()
            .min_w(px(0.))
            .p(px(spacing::LG))
            .border(px(1.))
            .border_color(paint(BORDER))
            .rounded(px(radius::LG))
            .bg(paint(SURFACE));
        if let Some(header) = self.header {
            frame = frame.child(
                view()
                    .mb(px(spacing::MD))
                    .font_weight(FontWeight::SEMIBOLD)
                    .child(header),
            );
        }
        frame = frame.child(self.content);
        if let Some(footer) = self.footer {
            frame = frame.child(
                view()
                    .mt(px(spacing::LG))
                    .pt(px(spacing::MD))
                    .border_t(px(1.))
                    .border_color(paint(BORDER))
                    .text_color(paint(FOREGROUND_SECONDARY))
                    .child(footer),
            );
        }
        frame.into_element()
    }
}
