use crate::theme::body;
use crate::{button, paint};
use nsh_core::{
    AccessibilityState,
    element::{ImageSrc, modal},
    prelude::*,
};
use puniyu_styles::{color::*, radius};

pub struct DisplayImage {
    src: ImageSrc,
    alt: String,
    preview: bool,
    width: Option<f32>,
    fallback: Option<String>,
}
pub fn image(src: impl Into<ImageSrc>, alt: impl Into<String>) -> DisplayImage {
    DisplayImage {
        src: src.into(),
        alt: alt.into(),
        preview: false,
        width: None,
        fallback: None,
    }
}
impl DisplayImage {
    pub fn width(mut self, width: f32) -> Self {
        self.width = Some(width);
        self
    }
    pub fn preview(mut self, preview: bool) -> Self {
        self.preview = preview;
        self
    }
    pub fn fallback(mut self, fallback: impl Into<String>) -> Self {
        self.fallback = Some(fallback.into());
        self
    }
}
impl IntoElement for DisplayImage {
    fn into_element(self) -> AnyElement {
        let failed = signal(self.src.is_empty());
        let open = signal(false);
        let fallback = self
            .fallback
            .unwrap_or_else(|| format!("{} 图片加载失败", self.alt));
        let mut frame = body().max_w_full();
        if let Some(width) = self.width {
            frame = frame.w(px(width));
        }
        frame
            .child(dynamic(move || {
                if failed.get() {
                    return text(fallback.clone())
                        .text_color(paint(FOREGROUND_SECONDARY))
                        .role(AccessibilityRole::Status)
                        .into_element();
                }
                let fail = move |_: &str| {
                    open.set(false);
                    failed.set(true);
                };
                let mut picture = nsh_core::prelude::image(self.src.clone())
                    .rounded(px(radius::MD))
                    .on_error(fail);
                if self.width.is_some() {
                    picture = picture.w_full();
                }
                if !self.preview {
                    return picture
                        .role(AccessibilityRole::Image)
                        .label(self.alt.clone())
                        .into_element();
                }
                let title = if self.alt.is_empty() {
                    "图片预览".to_string()
                } else {
                    self.alt.clone()
                };
                let src = self.src.clone();
                view()
                    .min_w(px(44.))
                    .min_h(px(44.))
                    .justify_center()
                    .rounded(px(radius::MD))
                    .focusable(true)
                    .role(AccessibilityRole::ImageButton)
                    .label(format!("预览图片 {}", self.alt))
                    .accessibility_state(AccessibilityState {
                        has_popup: true,
                        ..Default::default()
                    })
                    .cursor(nsh_core::Cursor::Pointer)
                    .hover(|s| s.ring(px(1.)).ring_color(paint(FOREGROUND_SECONDARY)))
                    .active(|s| s.ring(px(2.)).ring_color(paint(FOREGROUND_SECONDARY)))
                    .focus_visible(|s| {
                        s.outline(px(2.))
                            .outline_offset(px(2.))
                            .outline_color(paint(FOCUS))
                    })
                    .on_press(move || open.set(true))
                    .child(picture)
                    .child(when(open, move || {
                        let heading = view()
                            .flex_row()
                            .items_center()
                            .gap(px(12.))
                            .child(text(title.clone()).flex_1().role(AccessibilityRole::Header))
                            .child(button("关闭").on_press(move || open.set(false)));
                        let full_size = nsh_core::prelude::image(src.clone())
                            .role(AccessibilityRole::Image)
                            .label(title.clone())
                            .object_fit(ResizeMode::Contain)
                            .w_full()
                            .max_h(relative(0.7))
                            .on_error(fail);
                        let panel = body()
                            .role(AccessibilityRole::Dialog)
                            .label(title.clone())
                            .w_full()
                            .max_w(px(960.))
                            .rounded(px(radius::LG))
                            .bg(paint(SURFACE_RAISED))
                            .p(px(16.))
                            .gap(px(12.))
                            .child(heading)
                            .child(full_size);
                        modal()
                            .close_on_escape(true)
                            .close_on_backdrop_press(true)
                            .on_close(move || open.set(false))
                            .child(
                                view()
                                    .flex_1()
                                    .items_center()
                                    .justify_center()
                                    .p(px(16.))
                                    .child(panel),
                            )
                    }))
                    .into_element()
            }))
            .into_element()
    }
}
