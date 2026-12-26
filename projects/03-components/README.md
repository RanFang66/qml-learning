# P3 · 组件库与主题（ComponentGallery）

Week 3 的练习工程：手写 8 个可复用 QML 组件 + 一个支持 dark / light 切换的 `Theme.qml` 单例 + 一个简易 Storybook 展示页。

目标是把三件事做到位：

- **组件 API 一眼看懂**：`required property` 明确必填项、`property alias` 转发内部状态、`signal` 命名直白，每个组件顶部有 `/*! ... */` QML 文档注释；
- **切主题全部页面正确变色**：`Theme.dark` 一个开关，所有组件的颜色都是 `Theme.color*` 的绑定，切一次全页自动重算；
- **组件可独立复用**：组件不引用展示页的 id，除 `Theme` 外无隐式外部依赖（`ConfirmDialog` 额外依赖 `AppButton`）。

## 目录

```
03-components/
├── 03-components实现指导.html   # 分步实现指导（学习主线，先按它做）
├── CMakeLists.txt
├── CMakePresets.json            # windows / linux 两个 preset（从 01-bindings 复制）
├── main.cpp                     # Basic 风格 + loadFromModule("ComponentGallery", "Main")
├── README.md
├── assets/
│   └── icons/
│       └── gear.svg             # 通过 qt_add_qml_module RESOURCES 嵌入
└── qml/
    ├── Main.qml                 # ApplicationWindow + 顶部栏 + 主题开关 + GalleryPage
    ├── Theme.qml                # pragma Singleton：dark/light 调色板 + 间距/圆角/字号/尺寸/时长 token
    ├── GalleryPage.qml          # 简易 Storybook：8 个组件分组展示与交互
    ├── AppButton.qml            # 主题化按钮（primary / secondary / danger，checkable）
    ├── IconButton.qml           # 方形字形图标按钮
    ├── StatusLed.qml            # 连接指示灯（在线呼吸闪烁）
    ├── LabeledField.qml         # 标签 + 输入框 + 错误提示
    ├── Card.qml                 # 卡片容器（default property alias content）
    ├── SectionHeader.qml        # 分组标题 + 副标题 + 分割线
    ├── ConfirmDialog.qml        # 确认对话框（confirmed / canceled，复用 AppButton）
    └── Toast.qml                # 自动消失提示条（show(message, level)）
```

## 组件 API 速查表

| 组件 | 必填 / 关键 API | 信号 / 方法 | 依赖 |
|---|---|---|---|
| **AppButton** | `required property string label`；`variant: "primary" \| "secondary" \| "danger" \| "ghost"`；继承 Button 的 `enabled` / `checkable` / `checked` | 继承 `clicked()` | Theme |
| **IconButton** | `required property string glyph`；方形固定尺寸；继承 Button | 继承 `clicked()` | Theme（含 `iconFont`） |
| **StatusLed** | `required property bool online` | — | Theme |
| **LabeledField** | `required property string label`；`property alias text`（转发内部 TextField）；`placeholderText`；`errorText`；`echoModePassword` | `signal accepted()` | Theme |
| **Card** | `property string title`（可选）；`default property alias content`（子项自动进入内部 ColumnLayout）；`flat` | — | Theme |
| **SectionHeader** | `required property string text`；`property string subtitle`（可选） | — | Theme |
| **SegmentedControl** | `required property var options`；`property int currentIndex` | `signal selected(int index)` | Theme、AppButton |
| **ConfirmDialog** | `required property string message`；继承 `Dialog.title`；`confirmText` / `cancelText`；`danger` | `signal confirmed()`、`signal canceled()`；`open()` / `close()` | Theme、AppButton |
| **Toast** | `function show(message, level)`，`level: "info" \| "warn" \| "error"`；`messageQueue` / `maxQueueSize`（队列）；使用方用 anchors 定位 | `show()`；逐条显示，2.5s 后自动淡出 | Theme |

状态配色说明：

- AppButton / IconButton 覆盖 `background` 与 `contentItem`；状态优先级：禁用 → `down || checked` → `hovered` → 默认；`hoverEnabled: true` 才会触发悬停；`visualFocus` 显示焦点边框；
- AppButton 的 `ghost` 变体：透明底 + `colorOnGhost` 文字，hover 用 `colorSurface`、按下用 `colorSurfacePressed`；
- ButtonGroup：`checkable: true` + `ButtonGroup.group`，`exclusive: true` 互斥；AppButton 的 `down || checked` 共用按下态配色，选中项在鼠标移开后仍保持高亮；`SegmentedControl` 把这套封装成独立组件（`options` / `currentIndex` / `selected(int)`）；
- LabeledField 边框：`errorText` 非空 → 危险色；`activeFocus` → 强调色；否则边框色；`echoModePassword` 切换 `TextInput.Password`；
- Toast 三级背景色（`#1d4ed8` / `#b45309` / `#b91c1c`）配白字，对比度 ≥ 5:1（WCAG AA 要求 4.5:1）；`show()` 把消息入队（`maxQueueSize` 上限），逐条显示、每条 2.5s 自动淡出；
- 图标字体：`Theme.iconFont`（`FontLoader` 单例，`assets/fonts/unscii.ttf`）加载一次，`IconButton` 通过 `Theme.iconFontFamily` 引用；字体不含 `↻`/`✕`，Gallery 用 `☰`/`＋`/`x` 等已覆盖字形。

## Theme token 概览

`Theme.qml`（`pragma Singleton` + CMake `QT_QML_SINGLETON_TYPE TRUE`）：

| 分组 | token |
|---|---|
| Surface | `colorBg`、`colorSurface`、`colorSurfaceHover`、`colorSurfacePressed` |
| Text | `colorText`、`colorMuted`、`colorOnAccent`、`colorOnDanger`、`colorToastText`、`colorTransparent` |
| Border | `colorBorder` |
| Accent / Danger | `colorAccent`、`colorAccentHover`、`colorAccentPressed`、`colorDanger`、`colorDangerHover`、`colorDangerPressed` |
| Status | `colorSuccess`、`colorWarning`、`colorOffline`、`colorInfoBg`、`colorWarnBg`、`colorErrorBg` |
| Spacing | `spacingXs/S/M/L/Xl`、`pageMargin` |
| Radius / Border | `radiusS/M/L`、`borderWidth`、`dividerHeight` |
| Typography | `fontSizeCaption/Small/Body/Title/Display` |
| Sizes | `toolbarHeight`、`controlHeight`、`iconButtonSize`、`ledSize`、`dialogWidth`、`toastHeight`、`toastMaxWidth`、`cardMinWidth` |
| Motion | `animationFast`、`pulseDuration`、`toastDuration`、`pulseMinOpacity`、`disabledOpacity` |

`property bool dark: false` 为唯一可写属性；其余全部 `readonly`，颜色均为 `dark ? 深色 : 浅色` 的绑定。

组件内（除 `Theme.qml`）不出现字面颜色，尺寸/间距/时长均引用 `Theme.*`。

## 功能与操作

| 区域 | 说明 |
|---|---|
| 顶部栏 | 标题、`P3 · Components Library and Theme`、当前主题文字（Light theme / Dark theme）、主题 `Switch` |
| Buttons | AppButton 四种状态（primary / secondary / danger / disabled）+ IconButton（启用/禁用），点击弹 Toast；ButtonGroup 三选一互斥 + `Selected: ...` 标签 |
| Form | LabeledField：正常输入回车弹 `Accepted device name: ...`；错误态示例（`errorText` 红框 + 红字） |
| Status & Feedback | StatusLed 在线/离线；Info / Warn / Error 三个 Toast 级别按钮；`Delete device...` 打开 ConfirmDialog（danger 样式） |
| Cards | 三张 Card：在线设备、告警、嵌入的 `gear.svg`（`qrc:/qt/qml/ComponentGallery/assets/icons/gear.svg`） |
| Toast | 底部居中、按 level 换背景色、2.5s 自动淡出；`hideTimer.restart()` 保证重复触发重新计时 |
| 主题切换 | 右上角 Switch 切 `Theme.dark`，所有绑定自动重算；无需重启 |

## 构建与运行

在 `projects/03-components/` 目录下执行，产物落在仓库根的 `build/03-components/`。

### Linux（gcc + Qt 6.12.1）

```bash
cd projects/03-components
cmake --preset linux
cmake --build --preset linux

# 静态检查（要求零警告）
cmake --build --preset linux --target ComponentGallery_qmllint

# 运行（产物已带 rpath；显式加 LD_LIBRARY_PATH 仅作兜底）
LD_LIBRARY_PATH=/opt/Qt/6.12.1/gcc_64/lib ../../build/03-components/ComponentGallery
```

### Windows（llvm-mingw + Qt 6.12.1，Git Bash）

```bash
cd projects/03-components
D:/Qt/Tools/CMake_64/bin/cmake.exe --preset windows
D:/Qt/Tools/CMake_64/bin/cmake.exe --build --preset windows
D:/Qt/Tools/CMake_64/bin/cmake.exe --build --preset windows --target ComponentGallery_qmllint

PATH="/d/Qt/6.12.1/llvm-mingw_64/bin:$PATH" \
QT_ASSUME_STDERR_HAS_CONSOLE=1 \
../../build/03-components/ComponentGallery.exe
```

> 注意：
> - 构建类型固定 `RelWithDebInfo`（官方 Qt 6.12.1 安装包无 Debug 库）。
> - `qt_add_qml_module` 已加 `OUTPUT_DIRECTORY .../ComponentGallery_qml`，避免 Linux 下模块输出目录与同名可执行文件冲突。
> - `Theme.qml` 单例必须同时满足：文件首行 `pragma Singleton` + `CMakeLists.txt` 里的 `set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)`；改完要重新 configure。
> - `assets/icons/gear.svg` 通过 `RESOURCES` 嵌入，QML 引用路径为 `qrc:/qt/qml/ComponentGallery/assets/icons/gear.svg`；若 SVG 不显示，确认 Qt 安装带 SVG imageformat 插件。

## 进度与验收记录

| 内容 | 对应步骤 | 状态 |
|---|---|---|
| 骨架 / presets / CMakeLists / main.cpp / SVG 资源 | 第 1~2 步 | ✅ |
| `Theme.qml` 单例（dark/light + tokens） | 第 3 步 | ✅ |
| `AppButton`（Controls 定制、状态、ButtonGroup 支持） | 第 4 步 | ✅ |
| `IconButton` + SVG 资源嵌入 | 第 5 步 | ✅ |
| `StatusLed` | 第 6 步 | ✅ |
| `LabeledField`（alias / signal / 错误态） | 第 7 步 | ✅ |
| `Card` / `SectionHeader` | 第 8 步 | ✅ |
| `ConfirmDialog` | 第 9 步 | ✅ |
| `Toast`（三级背景色 + 自动消失） | 第 10 步 | ✅ |
| `GalleryPage` + `Main`（主题开关、展示页） | 第 11 步 | ✅ |
| `ComponentGallery_qmllint` 零警告 | 第 12 步 | ✅ |

验收检查（2026-12-23，Linux + Qt 6.12.1）：

- [x] **切主题全页变色**：`Theme.dark` false → true，窗口背景 `#f4f6f9 → #111827`，Card 背景 `#ffffff → #1f2937`，再切回恢复；主题 Switch `checked` 同步；
- [x] **组件内无硬编码颜色/魔法数字**：`grep '"#' qml/` 只命中 `Theme.qml`；尺寸/间距/时长均引用 `Theme.*`；
- [x] **API 清晰**：8 个组件均用 `required property` 标必填项、`signal` 命名直白，顶部带 `/*! ... */` 文档注释（见上方速查表）；
- [x] **可复制性实测**：把 `Theme.qml` + `StatusLed.qml` + `Toast.qml` 复制到一个全新的最小工程（`CopyTest`，URI 不同、无 GalleryPage/Main 依赖）→ 构建通过、`qmllint` 零警告、离屏运行无警告；`ConfirmDialog` 需同时复制 `AppButton.qml`；
- [x] 构建通过；离屏启动无 QML 警告；
- [x] 交互实测：Toast（出现/背景色/2.7s 后 opacity 0）、ConfirmDialog（打开/确认/关闭）、ButtonGroup（`Selected: Small`）、LabeledField（回车 → Toast `Accepted device name: PLC-01`）、SVG `Image.status == Ready`。

### 扩展练习（可选，未做）

- [ ] 给 AppButton 加 `"ghost"` 变体
- [ ] Toast 队列（多条消息依次显示）
- [ ] LabeledField 加 `echoMode` 密码框、Card 加 `flat` 风格
- [ ] 把 ButtonGroup + AppButton 封装成 `SegmentedControl`
- [ ] 用 `FontLoader` 字体图标重做 IconButton
- [ ] 组件文档补齐 `\qmlproperty` 列表

## 已知问题与遗留

- 主题切换是瞬时切换，没有颜色过渡动画（可选优化，例如给颜色加 `Behavior on color` 会明显增加复杂度/性能开销，一般不做）。
- `Main.qml` 的主题 `Switch` 用 `checked: Theme.dark` + `onToggled: Theme.dark = checked`：点击后 `checked` 的绑定会被控件内部赋值断开，目前只有这个 Switch 改主题所以保持一致；若以后别处也能改主题，需要改用 `Binding` 元素统一同步。
- `ConfirmDialog` 依赖 `AppButton` 与 `Theme` 两个外部文件，复制到新工程时需一并带上（README/组件注释已注明）。
- 扩展练习未做；`docs/notes/week-03.md`、`docs/interview/week-03.md` 已写。

## 质量记录（2026-12-23，Linux + Qt 6.12.1）

- 干净构建：4.06 s（Ninja + gcc 15.2，RelWithDebInfo）
- 产物：`build/03-components/ComponentGallery` 约 15 MB（RelWithDebInfo，含调试符号）
- 代码量：11 个 QML 文件 + `main.cpp` 共 935 行
- 静态检查：`ComponentGallery_qmllint` 零警告
- 运行：`QT_QPA_PLATFORM=offscreen` 启动无 QML 警告
- 帧率 / 内存：未在真实显示环境测

## 检查点自测要点

1. 点右上角主题 Switch：背景/卡片/文字/按钮/输入框/Toast/Dialog 全部一起切换，开关文字 Light theme ↔ Dark theme；
2. 悬停/按下/禁用 AppButton 与 IconButton，颜色各不相同；点 Disabled 无反应；
3. ButtonGroup 点 Small / Medium / Large：高亮只留一个，`Selected: ...` 同步；
4. 设备名输入 `PLC-01` 回车：底部弹 `[INFO]` 样式 Toast，约 2.5s 后淡出；
5. 地址输入框：红框 + 红字错误提示；点击它时边框变强调色；
6. 点 `Delete device...`：弹出确认框（Delete 为 danger 红按钮），Confirm/Cancel 各触发对应 Toast 并关闭；
7. Cards 区能看到 `gear.svg` 图标；窗口缩到 720×480 时可滚动且不重叠。
