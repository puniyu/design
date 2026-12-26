import { t } from '@/locale'

const labels: Record<string, [string, string, string, string]> = {
  locale: ['语言与地区', 'Language and region', '語言與地區', '言語と地域'],
  direction: ['排列方向', 'Layout direction', '排列方向', '配置方向'],
  align: ['交叉轴对齐方式', 'Cross-axis alignment', '交叉軸對齊方式', '交差軸の配置'],
  gap: ['相邻项间距', 'Space between items', '相鄰項間距', '項目の間隔'],
  wrap: ['空间不足时换行', 'Wrap overflowing items', '空間不足時換行', '項目の折り返し'],
  vertical: ['纵向排列', 'Stack vertically', '垂直排列', '縦に並べる'],
  axis: ['操作方向', 'Interaction axis', '操作方向', '操作方向'],
  side: ['抽屉打开方向', 'Drawer edge', '抽屜開啟方向', 'ドロワーの表示位置'],
  lines: ['显示行数', 'Line count', '顯示行數', '表示行数'],
  copyable: ['允许复制文本', 'Enable text copying', '允許複製文字', 'テキストのコピーを許可'],
  href: ['目标链接', 'Destination URL', '目標連結', 'リンク先'],
  external: ['作为外部链接打开', 'Open as an external link', '作為外部連結開啟', '外部リンクとして開く'],
  active: ['显示加载指示器', 'Show the loading indicator', '顯示載入指示器', '読み込み表示を有効化'],
  path: ['图标资源路径', 'Icon resource path', '圖示資源路徑', 'アイコンのパス'],
  text: ['显示文本', 'Displayed text', '顯示文字', '表示テキスト'],
  status: ['状态样式', 'Status appearance', '狀態樣式', '状態に応じた表示'],
  style: ['内联样式', 'Inline styles', '行內樣式', 'インラインスタイル'],
  name: ['标识名称', 'Identifier', '識別名稱', '識別名'],
  separator: ['条目分隔符', 'Item separator', '項目分隔符號', '項目の区切り'],
  arialabel: ['无障碍名称', 'Accessible name', '無障礙名稱', 'アクセシブルな名前'],
  invalid: ['标记校验失败', 'Mark as invalid', '標記驗證失敗', '無効な入力を示す'],
  indeterminate: ['显示不确定状态', 'Show indeterminate state', '顯示不確定狀態', '不確定状態を表示'],
  minrows: ['最少可见行数', 'Minimum visible rows', '最少可見行數', '最小表示行数'],
  maxrows: ['最多可见行数', 'Maximum visible rows', '最多可見行數', '最大表示行数'],
  maxlength: ['最大输入长度', 'Maximum input length', '最大輸入長度', '最大入力文字数'],
  autosize: ['按内容调整高度', 'Fit height to content', '依內容調整高度', '内容に合わせて高さを調整'],
  model: ['表单字段数据', 'Form field data', '表單欄位資料', 'フォームのデータ'],
  help: ['字段帮助信息', 'Field guidance', '欄位說明', '入力のヒント'],
  error: ['校验错误信息', 'Validation error message', '驗證錯誤訊息', '検証エラーメッセージ'],
  precision: ['小数位数', 'Decimal places', '小數位數', '小数点以下の桁数'],
  circle: ['显示为圆形', 'Use a circle', '顯示為圓形', '円形で表示'],
  radius: ['圆角半径', 'Corner radius', '圓角半徑', '角の半径'],
  diameter: ['头像直径', 'Avatar diameter', '頭像直徑', 'アバターの直径'],
  preview: ['允许预览图片', 'Enable image preview', '允許預覽圖片', '画像プレビューを許可'],
  width: ['显示宽度', 'Display width', '顯示寬度', '表示幅'],
  maxheight: ['最大显示高度', 'Maximum display height', '最大顯示高度', '最大表示高さ'],
  accept: ['允许的文件类型', 'Accepted file types', '允許的檔案類型', '許可するファイル形式'],
  maxsize: ['单个文件大小上限', 'Maximum file size', '單一檔案大小上限', 'ファイルサイズの上限'],
  beforeclose: ['关闭前检查', 'Check before closing', '關閉前檢查', '閉じる前の確認'],
  select: ['选择条目时调用', 'Called on selection', '選取項目時呼叫', '項目の選択時に呼び出す'],
  confirm: ['确认时调用', 'Called on confirmation', '確認時呼叫', '確定時に呼び出す'],
  cancel: ['取消时调用', 'Called on cancellation', '取消時呼叫', 'キャンセル時に呼び出す'],
  reset: ['重置表单时调用', 'Called on form reset', '重設表單時呼叫', 'リセット時に呼び出す'],
  navigate: ['接收 href 和 external 并执行跳转。未提供时链接禁用。', 'Handle navigation using href and external. The link is disabled without this callback.', '接收 href 和 external 並執行導向。未提供時連結停用。', 'href と external を受け取り遷移を実行します。未指定の場合、リンクは無効です。'],
  size: ['组件尺寸', 'Component size', '元件尺寸', 'コンポーネントのサイズ'],
  variant: ['外观样式', 'Visual variant', '外觀樣式', '表示スタイル'],
  disabled: ['禁用交互', 'Disable interaction', '停用互動', '操作を無効にする'],
  loading: ['显示加载状态', 'Show loading state', '顯示載入狀態', '読み込み中の表示'],
  readonly: ['禁止编辑', 'Prevent editing', '禁止編輯', '読み取り専用'],
  value: ['当前值', 'Current value', '目前值', '現在の値'],
  defaultvalue: ['初始值', 'Initial value', '初始值', '初期値'],
  checked: ['选中状态', 'Checked state', '勾選狀態', 'チェック状態'],
  label: ['组件标签', 'Component label', '元件標籤', 'ラベル'],
  title: ['标题内容', 'Title text', '標題內容', 'タイトル'],
  message: ['提示内容', 'Message text', '提示內容', 'メッセージ'],
  options: ['可选项', 'Available options', '可選項', '選択肢'],
  items: ['要展示的条目', 'Items to display', '要顯示的項目', '表示項目'],
  placeholder: ['空值时的提示', 'Hint when empty', '空值時的提示', '未入力時のヒント'],
  multiple: ['允许多选', 'Allow multiple selections', '允許多選', '複数選択を許可'],
  min: ['允许的最小值', 'Minimum allowed value', '允許的最小值', '最小値'],
  max: ['允许的最大值', 'Maximum allowed value', '允許的最大值', '最大値'],
  step: ['每次调整的增量', 'Adjustment increment', '每次調整的增量', '変更幅'],
  duration: ['显示时长', 'Display duration', '顯示時長', '表示時間'],
  open: ['是否打开', 'Open state', '是否開啟', '開閉状態'],
  expanded: ['已展开的节点', 'Expanded nodes', '已展開的節點', '展開中のノード'],
  required: ['是否必填', 'Require a value', '是否必填', '入力必須'],
  alt: ['图片替代文本', 'Alternative image text', '圖片替代文字', '画像の代替テキスト'],
  src: ['图片来源', 'Image source', '圖片來源', '画像の取得元'],
  default: ['主要内容', 'Main content', '主要內容', 'メインコンテンツ'],
  change: ['值变化时调用', 'Called when the value changes', '值變更時呼叫', '値の変更時に呼び出す'],
  click: ['激活时调用', 'Called on activation', '啟用時呼叫', '操作時に呼び出す'],
  close: ['关闭时调用', 'Called on close', '關閉時呼叫', '閉じたときに呼び出す'],
  submit: ['提交时调用', 'Called on submission', '提交時呼叫', '送信時に呼び出す'],
  classname: ['根元素的 CSS 类', 'Root CSS class', '根元素的 CSS 類別', 'ルートの CSS クラス'],
  focusnode: ['管理键盘焦点', 'Manage keyboard focus', '管理鍵盤焦點', 'キーボードフォーカスの管理'],
  ref: ['元素引用', 'Element reference', '元素參照', '要素への参照'],
  type: ['类型或语义', 'Type or semantic role', '類型或語意', '種類または役割'],
  validator: ['校验字段值', 'Validate the field value', '驗證欄位值', '入力値の検証'],
  request: ['执行上传', 'Perform the upload', '執行上傳', 'アップロード処理'],
  searchable: ['允许搜索选项', 'Enable option search', '允許搜尋選項', '選択肢を検索可能にする'],
  rowkey: ['行的唯一标识', 'Unique row identifier', '列的唯一識別碼', '行の一意な識別子'],
  columns: ['列定义', 'Column definitions', '欄位定義', '列の定義'],
  total: ['条目总数', 'Total item count', '項目總數', '項目の総数'],
  pagesize: ['每页条目数', 'Items per page', '每頁項目數', 'ページあたりの項目数'],
}

export function describe(name: string, kind: string, component: string) {
  const key = name.replace(/^(options\.|on(?=[A-Z_]))/, '').replaceAll('_', '').toLowerCase()
  if (component === 'PCron' && key === 'precision') {
    return t('省略时自动识别，分钟级需 5 个字段，秒级需 6 个字段', 'Omit to auto-detect. Minute requires 5 fields, second requires 6.', '省略時自動識別，分鐘級需 5 個欄位，秒級需 6 個欄位', '省略時は自動判定。分単位は 5 項目、秒単位は 6 項目')
  }
  if (component === 'PCron' && ['modelvalue', 'value', 'update:modelvalue', 'valuechange', 'changed'].includes(key)) {
    return t('手动输入 Cron 表达式，或点击右侧时钟图标打开选择器。无效输入也会保留。', 'Type a Cron expression or click the clock icon on the right to open the picker. Invalid input is preserved.', '手動輸入 Cron 表達式，或點選右側時鐘圖示開啟選擇器。無效輸入也會保留。', 'Cron 式を直接入力するか、右側の時計アイコンをクリックしてピッカーを開きます。無効な入力も保持されます。')
  }
  if (key === 'modelvalue' && /Dialog|Drawer/.test(component)) return t(...labels.open!)
  if (key === 'rows') return component === 'PTable' ? t('表格数据', 'Table data', '表格資料', '表のデータ') : t('可见行数', 'Visible rows', '可見行數', '表示行数')
  if (key.startsWith('update:')) return t('同步绑定值', 'Synchronize the bound value', '同步綁定值', 'バインド値の同期')
  if (key === 'options' && component === 'PToast') return t('提示样式与时长', 'Toast style and duration', '提示樣式與時長', '通知の種類と表示時間')
  if (key === 'value' && ['PText', 'PTypography'].includes(component)) return t(...labels.text!)
  const aliases: Record<string, string> = {
    orientation: 'direction', kind: 'type', nodes: 'items', elementref: 'ref', defaultchecked: 'checked',
    modelvalue: 'value', initialvalue: 'defaultvalue', child: 'default', children: 'default',
    changed: 'change', valuechange: 'change', pressed: 'click', press: 'click', submitted: 'submit', 'toast(message)': 'message',
  }
  const label = labels[aliases[key] ?? key]
  if (label) return t(...label)
  const words = name.replace(/_/g, ' ').replace(/([a-z])([A-Z])/g, '$1 $2').toLowerCase()
  if (kind === 'events') return t('事件回调', 'Event callback', '事件回呼', 'イベントコールバック')
  if (kind === 'slots') return t('自定义内容', 'Custom ' + words + ' content', '自訂內容', '表示内容のカスタマイズ')
  return t('设置 ' + name, 'Set ' + words, '設定 ' + name, name + ' の設定')
}
