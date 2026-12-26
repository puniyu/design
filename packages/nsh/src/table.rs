use crate::i18n::{t, tr};
use crate::navigation::control;
use crate::{
    paint,
    styles::{color::*, font, spacing},
};
use nsh_core::prelude::*;

mod column;
mod sort;
use crate::{ScrollAxis, scroll_area};
pub use column::TableColumn;
pub struct Table<T> {
    rows: Vec<T>,
    columns: Vec<TableColumn<T>>,
    label: Reactive<SharedString>,
    empty: Reactive<SharedString>,
}
pub fn table<T>(
    rows: impl IntoIterator<Item = T>,
    columns: impl IntoIterator<Item = TableColumn<T>>,
) -> Table<T> {
    Table {
        rows: rows.into_iter().collect(),
        columns: columns.into_iter().collect(),
        label: (|| t("table.label")).into_reactive(),
        empty: (|| t("table.empty")).into_reactive(),
    }
}
impl<T> Table<T> {
    pub fn label(mut self, v: impl Into<String>) -> Self {
        self.label = v.into().into_reactive();
        self
    }
    pub fn empty(mut self, v: impl Into<String>) -> Self {
        self.empty = v.into().into_reactive();
        self
    }
}
impl<T: 'static> IntoElement for Table<T> {
    fn into_element(self) -> AnyElement {
        let Self {
            rows,
            columns,
            label,
            empty,
        } = self;
        let sort = signal(None::<(usize, bool)>);
        let row = || {
            view()
                .role(AccessibilityRole::Row)
                .flex_row()
                .items_center()
                .border_b(px(1.))
                .border_color(paint(BORDER))
        };
        let mut head = row().bg(paint(SURFACE_MUTED));
        let mut widths = vec![];
        for (i, column) in columns.iter().enumerate() {
            let title = column.label.clone();
            let width = rows
                .iter()
                .map(|r| measure_text("14px sans-serif", &(column.display)(r)).0)
                .fold(
                    measure_text("bold 14px sans-serif", &title).0
                        + if column.compare.is_some() { 40. } else { 0. },
                    f32::max,
                )
                + 2. * spacing::MD;
            let width = width.max(64.);
            widths.push(width);
            let mut cell = view()
                .role(AccessibilityRole::ColumnHeader)
                .w(px(width))
                .flex_grow(1.)
                .py(px(spacing::SM))
                .px(px(spacing::MD));
            cell = if column.numeric {
                cell.items_end()
            } else {
                cell.items_start()
            };
            if column.compare.is_some() {
                let name = title.clone();
                let direction = move || {
                    sort.get()
                        .filter(|(index, _)| *index == i)
                        .map(|(_, asc)| asc)
                };
                let label = move || {
                    let value = t(match direction() {
                        Some(true) => "table.ascending",
                        Some(false) => "table.descending",
                        None => "table.unsorted",
                    });
                    tr("table.cell", &[("label", &name), ("value", &value)])
                };
                cell = cell.child(
                    control(label, false, false)
                        .on_press(move || sort.set(Some((i, direction() != Some(true)))))
                        .child(
                            text(move || {
                                format!(
                                    "{} {}",
                                    title,
                                    match direction() {
                                        Some(true) => "↑",
                                        Some(false) => "↓",
                                        None => "↕",
                                    }
                                )
                            })
                            .font_weight(FontWeight::BOLD)
                            .text_color(paint(FOREGROUND)),
                        ),
                );
            } else {
                cell = cell.child(
                    text(title)
                        .font_weight(FontWeight::BOLD)
                        .text_color(paint(FOREGROUND)),
                )
            }
            head = head.child(cell);
        }
        let body = dynamic(move || {
            let order = sort::sorted_rows(&rows, &columns, sort.get());
            let mut body = view().role(AccessibilityRole::RowGroup);
            if order.is_empty() {
                body = body.child(
                    row().child(
                        view()
                            .role(AccessibilityRole::Cell)
                            .p(px(spacing::XL))
                            .flex_1()
                            .child(
                                text(empty.clone())
                                    .text_center()
                                    .text_color(paint(FOREGROUND)),
                            ),
                    ),
                )
            }
            for item in order {
                let mut line = row();
                for (column, width) in columns.iter().zip(&widths) {
                    let value = (column.display)(item);
                    let content = text(value.clone())
                        .text_color(paint(FOREGROUND))
                        .text_size(px(font::BODY.size));
                    line = line.child(
                        view()
                            .role(AccessibilityRole::Cell)
                            .label({
                                let label = column.label.clone();
                                move || tr("table.cell", &[("label", &label), ("value", &value)])
                            })
                            .w(px(*width))
                            .flex_grow(1.)
                            .py(px(spacing::SM))
                            .px(px(spacing::MD))
                            .child(if column.numeric {
                                content.text_right()
                            } else {
                                content
                            }),
                    );
                }
                body = body.child(line)
            }
            body
        });
        let viewport = signal(px(0.));
        scroll_area(
            view()
                .min_w(move || viewport.get())
                .role(AccessibilityRole::Table)
                .label(label.clone())
                .child(head)
                .child(body),
        )
        .axis(ScrollAxis::Horizontal)
        .max_height(f32::MAX)
        .build()
        .label(label)
        .on_layout(move |bounds: &Bounds<Points>| viewport.set(bounds.size.width))
        .into_element()
    }
}
