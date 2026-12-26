# Puniyu Design

Puniyu 内部项目使用的 Sakura 组件库。Vue、React、NSH 和 Flutter 共用一套设计变量和组件文案。你可以在同一个 Playground 中预览 66 个组件、调整属性并查看各端示例。

## 运行 Playground

需要私有仓库的读取权限。仓库使用 Node.js 26.15.1、pnpm 12.30.1 和 Vite+ 1.12.0。安装 fnm 和 pnpm 后，在 Bash 中执行以下命令。

```sh
git clone https://github.com/puniyu/design.git
cd design
eval "$(fnm env --shell bash)"
fnm install
fnm use
pnpm install --frozen-lockfile
pnpm exec vp dev playground
```

打开 <http://localhost:10721>。页面使用 Vue 渲染预览，切换框架可查看对应的示例代码。

## 在项目中使用

### Vue 和 React

在应用目录中安装 Git 源码和 Sass。构建工具需要支持 TypeScript、SCSS 和所用框架的源码格式（Vue 单文件组件或 React TSX）。

```sh
pnpm add '@puniyu/design@git+https://github.com/puniyu/design.git#main'
pnpm add -D sass@1.109.0
```

若 pnpm 12 提示 `ERR_PNPM_IGNORED_BUILDS` 且仅涉及 `@parcel/watcher`，可参照 [pnpm-workspace.yaml](pnpm-workspace.yaml) 将该依赖的 `allowBuilds` 配置设为 `false`，再运行 `pnpm install`。

在应用入口引入一次全局样式。

```ts
import '@puniyu/design/style.scss'
```

**Vue 3.5**（`^3.5.0`）

```vue
<script setup lang="ts">
import { PButton } from '@puniyu/design/vue'
</script>

<template>
  <PButton variant="primary">保存</PButton>
</template>
```

**React 19**（`react` 和 `react-dom` 均为 `^19.0.0`）

```tsx
import { PButton } from '@puniyu/design/react'

export function SaveButton() {
  return <PButton variant="primary">保存</PButton>
}
```

### NSH

使用 Rust 1.97 或更高版本和 Cargo。在应用的 `Cargo.toml` 中加入依赖。

```toml
[dependencies]
nsh-core = "=0.11.0"
puniyu-design = { git = "https://github.com/puniyu/design.git", branch = "main" }
```

在视图中创建按钮。

```rust
use puniyu_design::{Locale, button, i18n};

let save = i18n(Locale::ZhCn, || {
    button("保存").on_press(|| println!("保存"))
});
```

### Flutter

用 FVM 选择 Flutter 3.47.0 或更高版本，随附的 Dart SDK 需满足 `^3.13.0`。在应用的 `pubspec.yaml` 中声明依赖，然后运行 `fvm flutter pub get`。

```yaml
dependencies:
  puniyu_design:
    git:
      url: https://github.com/puniyu/design.git
      ref: main
      path: packages/flutter
  material_ui: ^1.14.0
```

```dart
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_design/puniyu_design.dart';

void main() => runApp(MaterialApp(
  localizationsDelegates: const [
    PuniyuLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: PuniyuLocalizations.supportedLocales,
  home: Scaffold(
    body: PButton(onPressed: () {}, child: const Text('保存')),
  ),
));
```

## 主题与语言

Web 默认跟随系统。将 `<html>` 的 `data-theme` 设为 `light` 或 `dark` 可固定主题，移除该属性即可恢复跟随系统。NSH 使用宿主的自适应颜色，Flutter 读取 `Theme.of(context).brightness`。

组件内置文案支持 `zh-CN`、`zh-TW`、`en-US` 和 `ja-JP`。应用传入的按钮文字等内容由应用翻译。

| 平台 | 切换语言 | 默认行为 |
| --- | --- | --- |
| Vue | 从 `@puniyu/design/vue` 导入 `createI18n`，调用 `app.use(createI18n({ locale: 'en-US' }))`，也可传入 `Ref<string>` | 默认 `zh-CN` |
| React | 从 `@puniyu/design/react` 导入 `I18nProvider`，用 `<I18nProvider locale="en-US">…</I18nProvider>` 包裹组件 | 默认 `zh-CN` |
| NSH | 用 `i18n(Locale::EnUs, \|\| …)` 包裹视图，也可传入响应式语言值 | 默认 `Locale::ZhCn` |
| Flutter | 按上例注册委托，通过 `MaterialApp.locale` 指定语言 | 跟随应用的 `Localizations`，无法匹配时回退到 `zh-CN` |

## 源码与检查

- [Vue](packages/vue/src)、[React](packages/react/src)、[NSH](packages/nsh/src) 和 [Flutter](packages/flutter/lib) 分别实现各端组件。
- [样式](packages/styles) 包含 SCSS、Rust 和 Dart 设计变量。[语言包](packages/i18n/locales) 保存组件文案。
- [Playground 示例](playground/src/examples) 按组件组织。以[按钮](playground/src/examples/Button.vue)为例，同一文件包含预览和各端代码。

在仓库根目录安装锁定的依赖后，可按 [GitHub Actions 工作流](.github/workflows/check.yml) 在本地运行以下检查。Rust 使用 stable 工具链，Flutter 使用 3.50.4。

```sh
node packages/styles/check.mjs
node packages/i18n/check.mjs
node playground/check.mjs
pnpm exec vue-tsc --noEmit -p packages/vue
pnpm exec tsc --noEmit -p packages/react
pnpm exec vue-tsc --noEmit -p playground
pnpm exec vp build playground

cargo fmt --all -- --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked

fvm flutter pub get --enforce-lockfile
fvm flutter analyze --no-pub
fvm dart format --output=none --set-exit-if-changed packages/{flutter,i18n,styles}/lib
```

组件文案使用点分隔的键，如 `common.confirm` 对应 `packages/i18n/locales/zh-CN.json` 中 `common` 下的 `confirm`。同步修改四种语言后，运行 `node packages/i18n/check.mjs --write` 生成 TypeScript 类型声明、Rust 和 Dart 消息表，再运行 `node packages/i18n/check.mjs` 校验。

示例文案单独维护在 [playground/src/i18n/demo](playground/src/i18n/demo)，通过 `demo('button.save')` 读取。

工作流还会在临时项目中验证能否从当前 Git 提交安装各端依赖。
