use crate::styles;
use nsh_core::prelude::*;
pub(crate) fn paint(pair: styles::ColorPair) -> AdaptiveColor {
    AdaptiveColor::rgb(pair.light, pair.dark)
}

pub(crate) fn body() -> View {
    view()
        .text_size(px(14.))
        .line_height(px(21.))
        .text_color(paint(styles::color::FOREGROUND))
}
