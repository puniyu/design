use std::cmp::Ordering;

type Compare<T> = Box<dyn Fn(&T, &T) -> Ordering>;
pub struct TableColumn<T> {
    pub(super) label: String,
    pub(super) display: Box<dyn Fn(&T) -> String>,
    pub(super) compare: Option<Compare<T>>,
    pub(super) numeric: bool,
}
impl<T> TableColumn<T> {
    pub fn new(label: impl Into<String>, display: impl Fn(&T) -> String + 'static) -> Self {
        Self {
            label: label.into(),
            display: Box::new(display),
            compare: None,
            numeric: false,
        }
    }
    pub fn sort_by(mut self, compare: impl Fn(&T, &T) -> Ordering + 'static) -> Self {
        self.compare = Some(Box::new(compare));
        self
    }
    pub fn numeric(mut self, v: bool) -> Self {
        self.numeric = v;
        self
    }
}
