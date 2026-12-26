use crate::styles;
use nsh_core::prelude::*;
use puniyu_styles::font;
pub(crate) fn paint(pair: styles::ColorPair) -> AdaptiveColor {
    AdaptiveColor::rgb(pair.light, pair.dark)
}

pub(crate) fn body() -> View {
    view()
        .text_size(px(font::BODY.size))
        .line_height(px(font::BODY.size * font::BODY.line_height))
        .text_color(paint(styles::color::FOREGROUND))
}
