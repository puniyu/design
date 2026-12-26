use super::{
    Mode,
    option::{Entry, visible_rows},
};
use crate::choice::toggle;
use nsh_core::prelude::*;
use std::rc::Rc;

#[derive(Clone, Copy)]
pub(super) struct State {
    pub open: Signal<bool>,
    pub query: Signal<String>,
    pub active: Signal<Option<usize>>,
    pub expanded: Signal<Vec<usize>>,
    pub visible: Memo<Rc<Vec<usize>>>,
    pub initial: Memo<Option<usize>>,
    selected_index: Memo<Option<usize>>,
    enabled: Memo<Rc<Vec<usize>>>,
    disabled: Memo<bool>,
}
impl State {
    pub(super) fn new<T: Clone + PartialEq + 'static>(
        rows: Rc<Vec<Entry<T>>>,
        selected: Memo<Vec<T>>,
        edit: Option<Memo<String>>,
        auto: bool,
        disabled: Memo<bool>,
    ) -> Self {
        let open = signal(false);
        let query = signal(String::new());
        let active = signal(None::<usize>);
        let expanded = signal(Vec::<usize>::new());
        let options = rows.clone();
        let visible = computed(move || {
            let filter = if let Some(edit) = edit {
                edit.get().to_lowercase()
            } else {
                query.get().trim().to_lowercase()
            };

            expanded.with(|indices| Rc::new(visible_rows(&options, &filter, indices)))
        });
        let options = rows.clone();
        let enabled = computed(move || {
            Rc::new(
                visible
                    .get()
                    .iter()
                    .copied()
                    .filter(|&i| !options[i].disabled)
                    .collect::<Vec<_>>(),
            )
        });
        let options = rows.clone();
        let selected_index = computed(move || {
            let values = selected.get();
            let list = enabled.get();
            list.iter()
                .find(|&&i| values.contains(&options[i].value))
                .copied()
        });
        let initial = computed(move || {
            if auto {
                return None;
            }
            selected_index
                .get()
                .or_else(|| enabled.get().first().copied())
        });

        let state = Self {
            open,
            query,
            active,
            expanded,
            visible,
            initial,
            selected_index,
            enabled,
            disabled,
        };
        effect(move || {
            if disabled.get() {
                state.close()
            }
        });
        state
    }
    pub(super) fn close(self) {
        self.open.set(false);
        self.query.set(String::new());
        self.active.set(None)
    }
    pub(super) fn show(self) {
        if !self.disabled.get() && !self.open.get() {
            self.open.set(true);
            self.active.set(self.initial.get())
        }
    }
    pub(super) fn navigate<T>(
        self,
        key: &str,
        options: &[Entry<T>],
        mode: Mode,
        choose: &dyn Fn(usize),
    ) {
        let Self {
            disabled,
            enabled,
            active,
            expanded,
            open,
            ..
        } = self;
        let tree = mode == Mode::Tree;
        let auto = mode == Mode::Autocomplete;
        let searchable = matches!(mode, Mode::Search | Mode::Multiple | Mode::Autocomplete);
        if disabled.get() {
            return;
        }
        let list = enabled.get();
        match key {
            "Escape" | "Tab" => self.close(),
            "Enter" | " " if key != " " || !searchable => {
                if !open.get() {
                    self.show()
                } else if let Some(i) = active.get().filter(|i| list.binary_search(i).is_ok()) {
                    choose(i)
                }
            }
            "ArrowDown" | "ArrowUp" | "Home" | "End" => {
                let was_open = open.get();
                self.show();
                if list.is_empty() {
                    return;
                }
                if !was_open && !auto {
                    if key == "ArrowUp" && !tree && self.selected_index.get().is_none() {
                        active.set(list.last().copied());
                    }
                    return;
                }
                let index = active.get().and_then(|a| list.binary_search(&a).ok());
                let n = list.len();
                let next = match key {
                    "Home" => 0,
                    "End" => n - 1,
                    "ArrowUp" if tree && index == Some(0) => return,
                    "ArrowDown" if tree && index == Some(n - 1) => return,
                    "ArrowUp" => index.map_or(n - 1, |i| (i + n - 1) % n),
                    _ => index.map_or(0, |i| (i + 1) % n),
                };
                active.set(Some(list[next]))
            }
            "ArrowLeft" | "ArrowRight" if tree && open.get() => {
                if let Some(i) = active.get() {
                    let row = &options[i];
                    let right = key == "ArrowRight";
                    if row.branch && expanded.get().contains(&i) != right {
                        expanded.set(toggle(expanded.get(), i))
                    } else if right {
                        if let Some(next) = list.iter().find(|&&j| options[j].parent == Some(i)) {
                            active.set(Some(*next))
                        }
                    } else if let Some(parent) = row.parent {
                        active.set(Some(parent))
                    }
                }
            }
            _ => {}
        }
    }
}
