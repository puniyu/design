use crate::paint;
use crate::theme::body;
use nsh_core::{
    canvas::{LineCap, LineJoin},
    prelude::*,
};
use puniyu_styles::{ColorPair, color::*, spacing};

pub(super) fn centered() -> View {
    body()
        .items_center()
        .px(px(spacing::LG))
        .py(px(spacing::XL))
        .text_color(paint(FOREGROUND_SECONDARY))
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum FeedbackStatus {
    #[default]
    Info,
    Success,
    Warning,
    Danger,
}
impl FeedbackStatus {
    pub(super) fn colors(self) -> (ColorPair, ColorPair) {
        match self {
            Self::Info => (INFO_BACKGROUND, INFO_FOREGROUND),
            Self::Success => (SUCCESS_BACKGROUND, SUCCESS_FOREGROUND),
            Self::Warning => (WARNING_BACKGROUND, WARNING_FOREGROUND),
            Self::Danger => (DANGER_BACKGROUND, DANGER_FOREGROUND),
        }
    }
    pub(super) fn icon(self, width: f32) -> impl IntoElement {
        let path = match self {
            Self::Info => "M12 11v6M12 7v.5",
            Self::Success => "M7 12l3 3 7-7",
            Self::Warning => "M12 3 2 21h20ZM12 10v4m0 3v.5",
            Self::Danger => "M9 9l6 6m0-6-6 6",
        };
        canvas(move || {
            let fg = self.colors().1;
            let p = Painter::new()
                .scale(width / 24., width / 24.)
                .stroke_color(rgb(if dark() { fg.dark } else { fg.light }))
                .line_cap(LineCap::Round)
                .line_join(LineJoin::Round)
                .line_width(2.)
                .stroke_svg(path);
            if self == Self::Warning {
                p
            } else {
                p.stroke_svg("M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0")
            }
        })
        .w(px(width))
        .h(px(width))
        .flex_shrink_0()
        .accessible(false)
    }
}
pub(super) fn with_actions(frame: View, actions: Vec<AnyElement>, margin: f32) -> View {
    if actions.is_empty() {
        return frame;
    }
    let mut row = view()
        .flex_row()
        .flex_wrap()
        .justify_center()
        .gap(px(spacing::SM))
        .mt(px(margin));
    for action in actions {
        row = row.child(action);
    }
    frame.child(row)
}
