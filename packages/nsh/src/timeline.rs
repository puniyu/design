use crate::paint;
use crate::theme::body;
use nsh_core::prelude::*;
use puniyu_styles::color::*;
use puniyu_styles::spacing;

pub struct Timeline(Vec<(Option<String>, AnyElement)>);
pub fn timeline() -> Timeline {
    Timeline(vec![])
}
impl Timeline {
    pub fn item(mut self, time: Option<&str>, content: impl IntoElement) -> Self {
        self.0
            .push((time.map(String::from), content.into_element()));
        self
    }
}
impl IntoElement for Timeline {
    fn into_element(self) -> AnyElement {
        let mut frame = body().role(AccessibilityRole::List);
        let count = self.0.len();
        for (i, (time, content)) in self.0.into_iter().enumerate() {
            let mut row = view().pl(px(spacing::XL));
            if i + 1 < count {
                row = row.pb(px(spacing::LG)).child(
                    view()
                        .absolute()
                        .left(px(5.))
                        .top(px(12.))
                        .bottom(px(-8.))
                        .w(px(2.))
                        .bg(paint(BORDER)),
                );
            }
            if let Some(time) = time {
                row = row.child(
                    text(time)
                        .tabular_nums()
                        .text_color(paint(FOREGROUND_SECONDARY)),
                );
            }
            frame = frame.child(
                row.child(content).child(
                    view()
                        .absolute()
                        .top(px(5.))
                        .left(px(0.))
                        .w(px(12.))
                        .h(px(12.))
                        .rounded_full()
                        .bg(paint(ACCENT_FOREGROUND)),
                ),
            );
        }
        frame.into_element()
    }
}
