#[derive(Clone)]
pub struct ChoiceOption<T> {
    pub(crate) value: T,
    pub(crate) label: String,
    pub(crate) disabled: bool,
    pub(crate) children: Vec<Self>,
}
impl<T> ChoiceOption<T> {
    pub fn new(value: T, label: impl Into<String>) -> Self {
        Self {
            value,
            label: label.into(),
            disabled: false,
            children: vec![],
        }
    }
    pub fn disabled(mut self, disabled: bool) -> Self {
        self.disabled = disabled;
        self
    }
    pub fn children(mut self, children: impl IntoIterator<Item = Self>) -> Self {
        self.children = children.into_iter().collect();
        self
    }
}
pub(super) struct Entry<T> {
    pub(super) value: T,
    pub(super) label: String,
    lowercase: std::cell::OnceCell<String>,
    pub(super) disabled: bool,
    pub(super) parent: Option<usize>,
    pub(super) branch: bool,
    pub(super) depth: usize,
}
pub(super) fn flatten<T>(
    items: Vec<ChoiceOption<T>>,
    rows: &mut Vec<Entry<T>>,
    parent: Option<usize>,
    depth: usize,
) {
    for item in items {
        let index = rows.len();
        rows.push(Entry {
            value: item.value,
            label: item.label,
            lowercase: Default::default(),
            disabled: item.disabled,
            parent,
            branch: !item.children.is_empty(),
            depth,
        });
        flatten(item.children, rows, Some(index), depth + 1)
    }
}

pub(super) fn visible_rows<T>(rows: &[Entry<T>], filter: &str, expanded: &[usize]) -> Vec<usize> {
    let mut branches = vec![false; rows.len()];
    for &index in expanded {
        branches[index] = true;
    }
    let mut result = vec![];
    for (i, row) in rows.iter().enumerate() {
        let visible = row.parent.is_none_or(|parent| branches[parent])
            && (filter.is_empty()
                || row
                    .lowercase
                    .get_or_init(|| row.label.to_lowercase())
                    .contains(filter));
        branches[i] &= visible;
        if visible {
            result.push(i)
        }
    }
    result
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn hidden_branches_do_not_expose_expanded_descendants() {
        let branch = ChoiceOption::new(1, "Branch").children([ChoiceOption::new(2, "Leaf")]);
        let root = ChoiceOption::new(0, "Root").children([branch]);
        let mut rows = Vec::new();
        flatten(
            vec![root, ChoiceOption::new(3, "Other")],
            &mut rows,
            None,
            0,
        );
        assert_eq!(visible_rows(&rows, "", &[1]), [0, 3]);
        assert_eq!(visible_rows(&rows, "", &[0]), [0, 1, 3]);
        assert_eq!(visible_rows(&rows, "", &[0, 1]), [0, 1, 2, 3]);
        assert_eq!(visible_rows(&rows, "other", &[0, 1]), [3]);
    }
}
