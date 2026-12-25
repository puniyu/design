---
name: Sakura
version: alpha
---

# Puniyu Design · Sakura

Sakura 是视觉方向的暂用名。工作界面以白灰和石墨灰组织层次，樱粉留给主操作和当前选择。官网可扩大品牌区，文档与客户端保持中性。

## 主题与取值

表中的语义名称表示用途，可直接映射到各平台的样式变量。颜色按当前主题查表，字号、间距、圆角和控件尺寸分别查各自的尺度。尺寸均为逻辑单位，网页对应 CSS px。

应用提供「跟随系统 / 浅色 / 深色」，首次使用默认跟随系统。保存用户选择，启动时在首屏绘制前读取。跟随系统时根据系统外观选择浅色（light）或深色（dark），监听外观变化并同步更新页面和已打开的浮层。手动指定主题后保持该主题，切回跟随时立即读取系统外观。

### 示例 · 保存按钮

按下表设置「保存」的背景，三种状态的文字和图标都用 primary.foreground（#38232D）。

| 状态 | 背景 | 两种主题的取值 |
|---|---|---|
| 默认 | primary.base | #F2A7C3 |
| 悬停 | primary.hover | #ED97B8 |
| 按下 | primary.active | #E58AAF |

最小高度用 size.md（36），左右各留 spacing.lg（16），圆角用 radius.md（8）。文字用控件标签样式。触屏上将点击区域扩大到至少 44 × 44。

## 双主题颜色

| 颜色语义 | 浅色 | 深色 |
|---|---|---|
| background | #FAFAFA | #18181B |
| surface.base | #FFFFFF | #222225 |
| surface.raised | #FFFFFF | #29292D |
| surface.muted | #F4F4F5 | #27272A |
| surface.hover | #F0F0F2 | #2D2D31 |
| surface.active | #E8E8EB | #36363B |
| border.base | #E4E4E7 | #36363B |
| border.control | #888891 | #777780 |
| foreground.base | #242428 | #F4F4F5 |
| foreground.secondary | #62626C | #C4C4CC |
| foreground.muted | #71717A | #A1A1AA |
| primary.base | #F2A7C3 | #F2A7C3 |
| primary.foreground | #38232D | #38232D |
| primary.hover | #ED97B8 | #ED97B8 |
| primary.active | #E58AAF | #E58AAF |
| brand.subtle | #FDF0F5 | #FDF0F5 |
| brand.soft | #F6C7D9 | #F6C7D9 |
| accent.base | #FDF0F5 | #332830 |
| accent.foreground | #98506D | #F2A7C3 |
| link | #98506D | #F2A7C3 |
| focus | #A34F72 | #F2A7C3 |
| disabled.background | #F0F0F2 | #2D2D31 |
| disabled.foreground | #A1A1AA | #71717A |
| success.foreground | #23734C | #83D8A5 |
| success.background | #EDF8F1 | #20352A |
| warning.foreground | #85550D | #F5CA79 |
| warning.background | #FFF6E5 | #382F21 |
| danger.foreground | #B42338 | #FFA0AD |
| danger.background | #FFF0F1 | #40282E |
| info.foreground | #295DAD | #A5C7FF |
| info.background | #EEF4FF | #25334A |
| overlay | #18181B66 | #00000099 |

### 表面与对比度

页面用 background，面板用 surface.base，菜单和对话框用 surface.raised。弱化区域用 surface.muted。brand.subtle 和 brand.soft 在浅色、深色下都只用于装饰。

普通文字与底色对比度至少 4.5∶1，仅不可操作的禁用控件内的文字可豁免。正文用 foreground.base，辅助信息优先用 foreground.secondary。浅色下 foreground.muted 仅用于 surface.base 和 background，对比度分别为 4.83∶1 和 4.63∶1。

浅色下 foreground.muted 在 surface.muted、surface.hover、surface.active 上依次为 4.40∶1、4.25∶1、3.95∶1。会切换这些底色的行统一用 foreground.secondary 显示辅助信息。

必要图形、控件识别边界和焦点环与相邻表面对比度至少 3∶1。装饰分割线用 border.base，输入框等依靠边界识别的控件用 border.control。border.control 在 surface.hover 上两种主题均约为 3.09∶1，在 surface.active 上浅色为 2.87∶1、深色为 2.71∶1。与 surface.active 相邻的控件边界用 foreground.secondary 描边。

键盘聚焦时显示 focus-visible 外环，用 focus 色，宽 2，向外偏移 2。环与控件之间露出周围底色，容器留足空间，避免裁切。

正文链接用 link 并保留下划线。成功、警告、错误和信息提示分别用 success、warning、danger、info 的 foreground 与 background 配对，用文字说明状态，可附图标。

## 排版

| 用途 | fontSize | 字号 | 字重 | 行高倍率 |
|---|---|---:|---:|---:|
| 官网展示 | 4xl | 48 | 600 | 1.15 |
| 大标题 | 3xl | 32 | 600 | 1.25 |
| 应用页标题 | 2xl | 24 | 600 | 1.35 |
| 分区标题 | xl | 20 | 600 | 1.4 |
| 组件标题 | lg | 16 | 600 | 1.5 |
| 阅读正文 | lg | 16 | 400 | 1.65 |
| 应用正文 | md | 14 | 400 | 1.5 |
| 紧凑数据 | sm | 13 | 400 | 1.5 |
| 控件标签 | md | 14 | 500 | 1.4 |
| 小标签与注释 | xs | 12 | 500 或 400 | 1.5 |
| 代码 | sm | 13 | 400 | 1.6 |

品牌字标用 Nunito（700）。拉丁标题用 Nunito，正文与控件用 Nunito Sans，代码用 JetBrains Mono。数字表格使用等宽数字。

在页面根元素上设置 lang，局部语言变化时在容器或控件上标明。中日韩文字默认回退到 Noto Sans SC，繁体中文（zh-Hant、zh-TW、zh-HK、zh-MO）用 Noto Sans TC，日文（ja）用 Zen Maru Gothic。切回简体中文时设置 lang="zh-Hans"。

应用按需加载字体，组件库不附带字体文件。字体不可用时回退到系统字体或系统等宽字体。

仅前三档标题的拉丁文字调整字距，中文保持默认字距。em 以当前字号为基准。

| 字号档 | 字距 | 值 |
|---|---|---:|
| 4xl | tighter | -0.05em |
| 3xl | tight | -0.025em |
| 2xl | snug | -0.01em |

## 尺寸与布局

| 档位 | 间距 spacing | 圆角 radius | 控件最小高度 size | 图标 icon |
|---|---:|---:|---:|---:|
| xs | 4 | 4 | — | — |
| sm | 8 | 6 | 28 | 16 |
| md | 12 | 8 | 36 | 20 |
| lg | 16 | 12 | 44 | 24 |
| xl | 24 | 16 | — | — |
| 2xl | 32 | — | — | — |
| 3xl | 40 | — | — | — |
| 4xl | 48 | — | — | — |
| 5xl | 64 | — | — | — |
| 6xl | 96 | — | — | — |

相关元素间隔 8–12，分区间隔 24–32。按钮与输入框用 radius.md，左右内边距分别为 12–16 和 12。面板用 radius.lg，内边距 16–24。图标随控件档位选择，点击区域包含周围留白。

### 可用窗口宽度

| 宽度 | 导航与内容 |
|---|---|
| < 768 | 移动布局，侧栏收入抽屉，列表与详情单列切换，页面左右各留 16–20 |
| 768–1023 | 导航收为宽 56 的图标栏，空间不足时详情独占内容区 |
| ≥ 1024 | 桌面客户端导航宽 224–240，可折叠至 56，工具栏高 48–56，列表与详情可并排 |

窄屏及触屏上的操作目标至少 44 × 44，包括图标按钮。相邻目标的点击区域互不重叠。

官网内容居中，最大宽度取 1200–1280，窄屏将多栏改为单栏。文档正文最大宽度取 680–800，目录随导航收起。可用空间小于上限时正文随容器收缩。

长标题、表单标签和操作文字优先换行，容器随内容增高。操作组放不下时换行。单行列表截断时提供可通过键盘和触屏查看全文的详情。长链接允许断行，代码块和宽表格在自身区域横向滚动，避免整页横向溢出。

## 浮层与动效

普通面板用细分隔线。阴影依次给出水平偏移、垂直偏移、模糊半径和黑色不透明度。深色主题主要靠表面明度区分层次。

| 阴影 | 水平 | 垂直 | 模糊 | 黑色不透明度 | 用途 |
|---|---:|---:|---:|---:|---|
| shadow.md | 0 | 4 | 12 | 12% | 菜单、提示浮层 |
| shadow.lg | 0 | 12 | 32 | 18% | 对话框 |

遮罩用 overlay，八位色值末两位表示不透明度。只给遮罩本身着色，保持上层内容清晰。

每个页面或模态容器独立管理局部 z-index。由低到高排列如下。

| 层级 | 内容 |
|---:|---|
| 0 | 正文与面板 |
| 10 | 吸顶工具栏、固定导航 |
| 20 | 菜单与下拉列表 |
| 30 | 工具提示 |
| 40 | 模态遮罩 |
| 50 | 模态抽屉或对话框 |

模态容器内重新从 0 排序。对话框内的下拉菜单挂在该容器的浮层区，用局部 20，位于对话框正文之上并避开滚动区裁切。再打开模态框时在当前容器内使用 40 和 50，只有最上层模态框可交互。

| 动效 | 时长 | 用途 | 三次贝塞尔控制点 |
|---|---:|---|---|
| instant | 0ms | 立即更新、减少动态效果 | 无 |
| fast | 120ms | 悬停、按下 | (0.2, 0, 0, 1) |
| normal | 180ms | 选中变化 | (0.4, 0, 0.2, 1) |
| overlay | 240ms | 抽屉、对话框进出 | (0.4, 0, 0.2, 1) |

系统要求减少动态效果时统一使用 instant，加载进度仍用文字或数值表示。

## 组件与交互

### 状态与按钮

底色优先级从高到低为禁用、加载、按下、悬停、默认。禁用色 disabled.background 和 disabled.foreground 仅用于不可操作的控件。在控件外用 foreground.secondary 说明重要的禁用原因。

加载时保持该按钮变体的默认底色、尺寸、可读标签和可见的键盘焦点，显示进度并阻止重复触发。

选中标记、错误说明和键盘焦点独立保留。悬停或按下时仍能辨认当前项、错误字段和焦点位置。

| 按钮 | 用途 | 默认 | 悬停与按下 |
|---|---|---|---|
| primary | 区域内的主要操作 | primary.base 配 primary.foreground | 按保存示例只换底色 |
| secondary | 次要操作 | 常规面板上用 surface.base 配 foreground.base，border.control 描边 | 悬停用 surface.hover，按下用 surface.active 并改用 foreground.secondary 描边 |
| ghost | 工具栏轻量操作 | 透出所在表面，文字用 foreground.base | 依次用 surface.hover、surface.active |
| danger | 删除等破坏性操作 | danger 配对，标签写明动作 | 悬停加 danger.foreground 描边，按下改为双倍线宽的内描边 |

链接用于跳转，按钮用于执行操作。按钮用 Enter 或空格触发。纯图标按钮提供可访问名称。提交开始即锁定提交入口，包括回车提交，完成或失败后解除，失败时保留输入并允许重试。

### 表单

输入框用 surface.base、foreground.base 和 border.control。悬停加深或提亮边界至 foreground.secondary，聚焦显示外环。提供始终可见且关联控件的标签，占位文字仅作示例。只读字段保留正常文字对比度，允许聚焦、选择和复制。

字段校验失败用 danger.foreground 描边，在字段旁用 danger 配对说明原因和修复方法。保留输入，向辅助技术标明无效状态并关联错误说明。提交时若校验未通过，聚焦首个无效字段。

复选框用于多选，单选按钮用于组内互斥选择，开关用于立即生效的设置。标签可点击，向辅助技术提供名称、分组和当前状态。空格切换复选框和开关，方向键切换组内单选项。

未选中时用 border.control 描边，可操作行内的未选中控件统一用 foreground.secondary 描边。选中用 primary.base 配 primary.foreground 的勾、圆点或滑块。浅色主题用 primary.foreground 勾勒选中控件的外缘，深色主题让 primary.base 的粉色外缘直接贴邻周围表面。开关用滑块位置表示状态。

### 导航、列表与表格

普通导航用中性前景。当前项用 accent.base 配 accent.foreground，加粗并保留位置标记，向辅助技术标明当前项。图标栏提供可访问名称和工具提示。

可操作行悬停用 surface.hover，按下用 surface.active。多选行保留勾选框。表格列标题关联数据单元格，数值右对齐，排序按钮显示方向并公布排序状态。

### 反馈与弹层

- 加载时标明正在处理的内容，向辅助技术公布忙碌状态和完成结果。
- 空状态说明当前范围。没有数据时给出创建入口，筛选无结果时提供清除筛选操作。
- 短暂的成功提示不阻塞操作、不抢焦点。模态框内操作的反馈显示在当前模态框内。
- 网络或服务器请求失败时说明受影响的内容，保留已有数据，提供重试或明确的恢复步骤。
- 菜单由触发按钮打开并公布展开状态。上下方向键移动，Enter 选择，Esc 关闭并返回触发按钮，Tab 离开菜单。
- 工具提示在悬停或聚焦时出现，移开且失焦后隐藏，Esc 可关闭。必要说明直接放在界面中，提示内不放操作。
- 对话框提供可访问标题和明确的关闭按钮。打开时聚焦首个合适控件，破坏性确认优先聚焦取消。仅模态对话框和模态抽屉隔离背景，让 Tab 与 Shift+Tab 在内部循环。关闭后焦点回到触发控件，若已移除则移至相邻的合理位置。

Esc 每次只关闭最上层可关闭的浮层。对话框内打开菜单时，第一次关闭菜单，再次关闭对话框。

## 验收与维护

- 切换浅色、深色并重启，确认偏好保留。跟随系统时切换系统外观，检查已打开的菜单、文字、边界和焦点对比度。
- 在 767、768、1023、1024 宽度检查导航切换、长标签、表格滚动和触控区域。
- 只用键盘走完填写、校验、重试、打开与关闭嵌套浮层，确认焦点可见、提交只执行一次。开启减少动态效果后复查。

调整基础值时同步核对语义配对、组件状态和示例。组件负责交互优先级和排版组合，应用负责主题持久化。

此前的 surface.secondary 对应 surface.muted，foreground 改为 foreground.base，错误反馈用 danger 配对。旧版浮层底色改用 surface.raised。迁移时注意 spacing.md 为 12，fontSize.md 为 14，size.md 为 36。
