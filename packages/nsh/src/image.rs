use crate::i18n::{localized_button, t, tr};
use crate::paint;
use crate::theme::body;
use nsh_core::{
    AccessibilityState,
    element::{ImageSrc, modal},
    prelude::*,
};
use puniyu_styles::{color::*, radius, size, spacing};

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
        let mut frame = body().max_w_full();
        if let Some(width) = self.width {
            frame = frame.w(px(width));
        }
        frame
            .child(dynamic(move || {
                if failed.get() {
                    let fallback = self.fallback.clone();
                    let alt = self.alt.clone();
                    return text(move || {
                        fallback.clone().unwrap_or_else(|| {
                            if alt.is_empty() {
                                t("image.failed")
                            } else {
                                tr("image.failedAlt", &[("alt", &alt)])
                            }
                        })
                    })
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
                let alt = self.alt.clone();
                let title: Reactive<SharedString> = (move || {
                    if alt.is_empty() {
                        t("image.preview")
                    } else {
                        alt.clone()
                    }
                })
                .into_reactive();
                let alt = self.alt.clone();
                let src = self.src.clone();
                view()
                    .min_w(px(size::TOUCH))
                    .min_h(px(size::TOUCH))
                    .justify_center()
                    .rounded(px(radius::MD))
                    .focusable(true)
                    .role(AccessibilityRole::ImageButton)
                    .label(move || {
                        if alt.is_empty() {
                            t("image.preview")
                        } else {
                            tr("image.previewAlt", &[("alt", &alt)])
                        }
                    })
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
                            .gap(px(spacing::MD))
                            .child(text(title.clone()).flex_1().role(AccessibilityRole::Header))
                            .child(
                                localized_button("common.close").on_press(move || open.set(false)),
                            );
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
                            .p(px(spacing::LG))
                            .gap(px(spacing::MD))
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
                                    .p(px(spacing::LG))
                                    .child(panel),
                            )
                    }))
                    .into_element()
            }))
            .into_element()
    }
}
