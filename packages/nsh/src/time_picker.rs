use crate::DatePicker;
use nsh_core::prelude::*;

pub type TimePicker = DatePicker;
pub fn time_picker(value: Signal<String>) -> TimePicker {
    DatePicker::time(value)
}
