export type TranslationArgs =
  | [
      key:
        | "color.blue"
        | "color.green"
        | "color.hex"
        | "color.invalid"
        | "color.label"
        | "color.red"
        | "common.all"
        | "common.apply"
        | "common.cancel"
        | "common.clear"
        | "common.close"
        | "common.collapse"
        | "common.confirm"
        | "common.copied"
        | "common.copy"
        | "common.copyFailed"
        | "common.disabled"
        | "common.empty"
        | "common.end"
        | "common.expand"
        | "common.loading"
        | "common.next"
        | "common.previous"
        | "common.remove"
        | "common.reset"
        | "common.retry"
        | "common.search"
        | "common.select"
        | "common.start"
        | "common.submit"
        | "common.unavailable"
        | "cron.auto"
        | "cron.bounded"
        | "cron.choose"
        | "cron.daily"
        | "cron.day"
        | "cron.eachMinute"
        | "cron.eachSecond"
        | "cron.end"
        | "cron.every"
        | "cron.five"
        | "cron.fri"
        | "cron.hour"
        | "cron.hourly"
        | "cron.integer"
        | "cron.interval"
        | "cron.label"
        | "cron.minute"
        | "cron.minutePrecision"
        | "cron.mode"
        | "cron.mon"
        | "cron.month"
        | "cron.multiple"
        | "cron.nine"
        | "cron.onHour"
        | "cron.order"
        | "cron.preview"
        | "cron.range"
        | "cron.required"
        | "cron.sat"
        | "cron.second"
        | "cron.secondPrecision"
        | "cron.single"
        | "cron.start"
        | "cron.step"
        | "cron.sun"
        | "cron.sundayHint"
        | "cron.thu"
        | "cron.tue"
        | "cron.value"
        | "cron.wed"
        | "cron.weekday"
        | "cron.workdays"
        | "date.end"
        | "date.label"
        | "date.order"
        | "date.start"
        | "display.copyRequested"
        | "display.copying"
        | "display.processing"
        | "display.progress"
        | "form.clearValidation"
        | "form.failed"
        | "image.failed"
        | "image.preview"
        | "input.compose"
        | "input.email"
        | "input.number"
        | "input.url"
        | "navigation.breadcrumb"
        | "navigation.completed"
        | "navigation.menu"
        | "navigation.scrollArea"
        | "navigation.splitter"
        | "navigation.steps"
        | "navigation.tabs"
        | "overlay.closeNotification"
        | "overlay.closeToast"
        | "overlay.error"
        | "overlay.info"
        | "overlay.success"
        | "overlay.warning"
        | "pagination.label"
        | "select.cascader"
        | "select.noMatch"
        | "select.noOptions"
        | "select.required"
        | "select.separator"
        | "select.tree"
        | "table.ascending"
        | "table.descending"
        | "table.empty"
        | "table.label"
        | "table.unsorted"
        | "time.label"
        | "tree.label"
        | "upload.cancelled"
        | "upload.choose"
        | "upload.failure"
        | "upload.pending"
        | "upload.pickFailed"
        | "upload.selected"
        | "upload.success"
        | "upload.upload"
        | "upload.uploading",
      params?: Record<string, never> | undefined
    ]
  | [
      key:
        | "color.screen"
        | "cron.edit"
        | "cron.format"
        | "cron.multiLabel"
        | "cron.reverse"
        | "cron.stepBase"
        | "cron.wildcard"
        | "upload.cancelFile"
        | "upload.read"
        | "upload.removeFile"
        | "upload.retryFile"
        | "upload.uploadFile",
      params: { name: string | number }
    ]
  | [key: "cron.at", params: { period: string | number; time: string | number }]
  | [key: "cron.checkRange" | "date.range", params: { max: string | number; min: string | number }]
  | [key: "cron.checkStep", params: { width: string | number }]
  | [key: "cron.constraints", params: { fields: string | number }]
  | [key: "cron.count", params: { actual: string | number; count: string | number }]
  | [
      key:
        | "cron.fields"
        | "cron.presets"
        | "cron.select"
        | "form.required"
        | "input.decrease"
        | "input.increase"
        | "select.collapse"
        | "select.expand"
        | "tree.toggle",
      params: { label: string | number }
    ]
  | [
      key:
        | "cron.invalid",
      params: { max: string | number; min: string | number; name: string | number; width: string | number }
    ]
  | [
      key:
        | "cron.limits",
      params: { max: string | number; min: string | number; name: string | number }
    ]
  | [
      key:
        | "cron.minuteStep"
        | "cron.minutes"
        | "cron.secondStep"
        | "cron.seconds",
      params: { n: string | number }
    ]
  | [key: "cron.original", params: { token: string | number }]
  | [key: "cron.stepLimits", params: { name: string | number; width: string | number }]
  | [key: "cron.weekly", params: { day: string | number }]
  | [key: "cron.weeklyRange", params: { end: string | number; start: string | number }]
  | [key: "image.failedAlt" | "image.previewAlt", params: { alt: string | number }]
  | [key: "input.max", params: { max: string | number }]
  | [key: "input.min", params: { min: string | number }]
  | [key: "input.step", params: { step: string | number }]
  | [key: "pagination.page", params: { page: string | number; total: string | number }]
  | [key: "select.level", params: { label: string | number; level: string | number }]
  | [key: "table.cell", params: { label: string | number; value: string | number }]
  | [
      key:
        | "tree.position",
      params: { level: string | number; position: string | number; total: string | number }
    ]
  | [key: "upload.failureDetail", params: { message: string | number }]
  | [key: "upload.format", params: { accept: string | number; name: string | number }]
  | [key: "upload.size", params: { name: string | number; size: string | number }]
