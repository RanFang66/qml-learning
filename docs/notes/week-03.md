# 第 3 周：组件库与主题（P3 / ComponentGallery）

- 项目：`projects/03-components/`
- 日期：2026-12-21 ~ 2026-12-23
- 配套：`projects/03-components/03-components实现指导.html`、`projects/03-components/README.md`、`docs/interview/week-03.md`

## 本周目标

- [x] 完成 P3 第 1~11 步：骨架/CMake/main、Theme 单例、8 个组件、GalleryPage 展示页与 Main 主题开关
- [x] `ComponentGallery_qmllint` 零警告（第 12 步）
- [x] 验收三大项：切主题全页变色、组件内无硬编码颜色/魔法数字、组件可独立复制复用
- [x] 可复制性实测（Theme + StatusLed + Toast 复制到新工程构建/检查/运行通过；ConfirmDialog 依赖 AppButton 已注明）
- [x] 英文文案、命名与注释修正；README、复盘笔记、知识点/面试问答
- [ ] 扩展练习（可选，未做：ghost 变体、Toast 队列、密码框/flat 卡、SegmentedControl、字体图标、`\qmlproperty` 文档）

## 做了什么

- 项目路径：`projects/03-components/`
- 关键文件：

| 文件 | 职责 |
|---|---|
| `CMakeLists.txt` / `main.cpp` | ComponentGallery：`OUTPUT_DIRECTORY` 错开同名目录、`QT_QML_SINGLETON_TYPE` 注册 Theme 单例、`RESOURCES assets/icons/gear.svg`、Basic 风格、`loadFromModule("ComponentGallery", "Main")` |
| `qml/Theme.qml` | `pragma Singleton`：`dark` 开关 + light/dark 两套调色板；Surface / Text / Border / Accent / Danger / Status / Spacing / Radius / Typography / Sizes / Motion token，除 `dark` 外全部 `readonly` 绑定 |
| `qml/AppButton.qml` | 继承 Button，覆盖 `background` 与 `contentItem`；`required property string label`、`variant: primary/secondary/danger`；状态：禁用→`down\|\|checked`→`hovered`→默认；`visualFocus` 焦点边框 |
| `qml/IconButton.qml` | 方形字形按钮，`required property string glyph`；透明背景 + hover/pressed/checked/禁用配色 |
| `qml/StatusLed.qml` | `required property bool online`；在线呼吸闪烁（`SequentialAnimation` + `onStopped` 复位） |
| `qml/LabeledField.qml` | `required property string label`、`property alias text`、`placeholderText`、`errorText`、`signal accepted()`；TextField 边框按错误/聚焦/默认着色 |
| `qml/Card.qml` | `property string title` 可选、`default property alias content: body.data`；`implicitHeight` 绑定内部 `implicitHeight` |
| `qml/SectionHeader.qml` | `required property string text` + 可选 `subtitle` + 分割线 |
| `qml/ConfirmDialog.qml` | Dialog 定制 background/contentItem/footer；`required property string message`、`confirmText`/`cancelText`、`danger`；`confirmed()`/`canceled()` 信号；按钮复用 AppButton |
| `qml/Toast.qml` | `show(message, level)`；info/warn/error 三级深色背景 + 白字；`hideTimer.restart()` 重新计时；不自己写 anchors，由调用方定位 |
| `qml/GalleryPage.qml` | 简易 Storybook：Buttons（含 ButtonGroup）、Form、Status & Feedback、Cards（含嵌入 SVG）、ConfirmDialog、Toast |
| `qml/Main.qml` | ApplicationWindow + ToolBar（标题 / 主题文字 / 主题 Switch）+ GalleryPage |
| `assets/icons/gear.svg` | 通过 `RESOURCES` 嵌入并在 Cards 区用 `Image` 展示 |

### 验收与实测结果（Linux + Qt 6.12.1，2026-12-23）

- 构建通过；`ComponentGallery_qmllint` **零警告**；离屏启动无 QML 警告；
- 主题切换：窗口背景 `#f4f6f9 ↔ #111827`、Card 背景 `#ffffff ↔ #1f2937`；主题文字 Light theme ↔ Dark theme；Switch `checked` 同步；
- 组件内无字面颜色：`grep '"#' qml/` 只命中 `Theme.qml`；
- Toast：出现在底部固定位置（滚动 `contentY=200` 后位置不变），背景 `#1d4ed8`（info），2.7s 后 `opacity=0`；
- ConfirmDialog：打开 → 点 Delete → 触发 `onConfirmed` 并关闭；Cancel/Esc 同理；danger 按钮红色；
- ButtonGroup：点 Small → `Selected: Small`，互斥高亮；
- LabeledField：输入 `PLC-01` 回车 → Toast `Accepted device name: PLC-01`；错误态字段红框 + 红字；
- SVG：`Image.status == Image.Ready`（36×36）；资源路径 `qrc:/qt/qml/ComponentGallery/assets/icons/gear.svg`；
- **可复制性**：新建 `CopyTest` 最小工程（只复制 `Theme.qml` + `StatusLed.qml` + `Toast.qml`，URI 不同）→ 构建通过、`qmllint` 0 警告、运行无警告；`ConfirmDialog` 额外依赖 `AppButton.qml`（已在 README 注明）。

## 三个新认知

1. **Qt Quick Controls 的定制入口是 `background` / `contentItem`（以及 indicator/handle），不是 `color`。**
   Control 自己不画东西，把绘制委托给这些可替换子项；自定义样式 = 换子项 + 根据状态属性（`enabled` / `down` / `hovered` / `checked` / `visualFocus`）绑颜色。两个最容易忽略的点：Button 的 `hovered` 需要 `hoverEnabled: true` 才会变 true；用 ButtonGroup 时按钮的 `checked` 会一直保持 true，自定义 background 必须把 `checked` 也纳入配色（否则选中项看不出）。另一种改法是覆盖 `palette.text` / `palette.highlightedText`，但依赖当前风格内部实现，不如覆盖子项可控。
2. **组件 API 是设计出来的，不是“能跑就行”。**
   `required property` 把必填项写进签名（漏传 qmllint/运行期都报错）；`property alias` 把对外属性直接映射到内部控件（LabeledField.text → field.text，不复制状态）；`default property alias` 把花括号里的子项收进内部容器（Card.content → body.data）；对外事件用语义化 `signal`（`accepted`、`confirmed`、`canceled`），内部按钮点击不直接暴露给调用方；组件顶部用 `/*! ... */` 写 API 文档；组件里不引用外部页面 id，依赖只有显式的 `Theme`（ConfirmDialog 还有 `AppButton`）——所以复制到新工程即可用。
3. **主题 = 单例 + 只读绑定，一致性靠“不写死”。**
   `Theme.dark` 是唯一可写属性，所有颜色 token 都是 `dark ? 深色 : 浅色` 的 `readonly property` 绑定；组件颜色再绑定到 token，所以一个开关牵动全页。单例必须两处配合：`pragma Singleton` + CMake `QT_QML_SINGLETON_TYPE TRUE`。主题设计还要考虑对比度（文字/背景 ≥ 4.5:1，Toast 三个级别都选了深色底 + 白字）。另外资源嵌入走 `RESOURCES`（`qrc:/qt/qml/<URI>/...`），和服务端无关的常量/颜色/尺寸/时长全部收进 Theme，`qmllint` 才不会报 `Qt.transparent` 之类的 missing-property，也更利于第 4 周之后复用。

## 踩坑记录

| 现象 | 原因 | 解决 | 最小复现 |
|---|---|---|---|
| `qmllint` 报 `Member "transparent" not found on type "QtObject" [missing-property]` | 组件里写了 `Qt.transparent`，Qt 6.12 的 qmllint 类型里不认 | Theme 加 `colorTransparent: "transparent"`，组件用 `Theme.colorTransparent` | `IconButton { background: Rectangle { color: Qt.transparent } }` |
| 所有组件颜色/尺寸变成 undefined，报 `Unable to assign [undefined] to int/double/QColor` | Theme 只写了 `pragma Singleton`，没加 CMake 属性（qmldir 里没有 `singleton Theme`） | `set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)`，重新 configure | 删除那行 CMake 后构建 |
| 按钮悬停颜色不变 | `hovered` 一直是 false（Button 默认 `hoverEnabled: false`） | AppButton / IconButton 设 `hoverEnabled: true` | 鼠标悬停自定义按钮观察 `hovered` |
| ButtonGroup 选中项松开鼠标后看不出选中 | 自定义 background 只看 `down`，没处理 `checked` | `(root.down \|\| root.checked)` 共用按下态配色 | ButtonGroup + checkable AppButton |
| 点 IconButton "＋" 弹的 Toast 与预期参数不符 | `toast.show(qsTr(qsTr("Add clicked"), "info"))` 括号嵌错，`"info"` 变成了 qsTr 的消歧参数，`show()` 只收到 1 个参数（碰巧走默认 info） | `toast.show(qsTr("Add clicked"), "info")` | GalleryPage IconButton onClicked |
| 把 Toast / ConfirmDialog 放进 ScrollView 内部 | 它们成了 Flickable 内容/布局子项，Toast 靠 `anchors.bottom: parent.bottom` 依赖内部 contentItem 行为；若再放进 Column/Layout 会直接报 `Cannot specify top, bottom, ... anchors for items inside Column`（可在新工程复制测试中复现） | 移到 ScrollView 外面，作为 `page` 的直接子项；`anchors.horizontalCenter: parent.horizontalCenter` | 复制测试里 Toast 放 Column 内 |
| 深色主题下 warning 数字变成亮红色 | `colorWarning` 深色值写成 `#fb2f24`（像 `#fbbf24` 的笔误） | 改回 `#fbbf24` | Theme.qml |
| `Theme.qml` 里 `borderHeight` 与 `dividerHeight` 重复且前者无用 | 重复定义的 token | 删掉 `borderHeight`，统一用 `dividerHeight` | grep borderHeight |
| 工程名 / 应用名不一致 | `project(ComponetGallery` 拼错、`setApplicationName("ComponentsGallery")` 与 target/URI 不一致 | 统一为 `ComponentGallery` | CMakeLists.txt / main.cpp |
| ConfirmDialog 文档注释与代码不一致 | 注释里 `tilte` / `confirmeText / cancel Text` 拼写错；`contentItem` 上多余的 `Layout.fillWidth: true`（Popup content 不在 Layout 中） | 注释改 `title` / `confirmText / cancelText`；删掉多余的 `Layout.fillWidth` | ConfirmDialog.qml |
| 英文文案/注释拼写（`secondaryi`、`diabled`、`contenet`、`embeded`、`gear.svg(RESOURCES)`、`platte`、`visualFoucs`、`inherinted` 等） | 快速手写未回头校对 | 逐项修正 | 见项目文件 |

## 自测

- **Control 定制两种方式**：覆盖 `background`/`contentItem`（并按状态属性绑颜色，最可控）；或覆盖 `palette.text` / `palette.highlightedText`（依赖风格用 palette 取色，Basic 可用）。
- **`required property` / `property alias` / `default property alias`**：前者强制实例化传值；中者把对外属性转发到内部对象；后者把子项收进内部布局容器。
- **主题切换为什么全部自动变色**：`Theme.dark` → 颜色 token 绑定重算 → 组件属性绑定重算；未变色通常是写了字面颜色或赋值断绑。
- **单例两个条件**：`pragma Singleton` + CMake `QT_QML_SINGLETON_TYPE TRUE`。
- **可复制性**：组件只依赖 Theme（+ ConfirmDialog 依赖 AppButton）；复制这两个/三个文件即可，资源路径按模块 URI 前缀调整。
- **qmllint 结果**：`ComponentGallery_qmllint` 零警告。

## 性能/质量数据

- 干净构建：4.06 s（Ninja + gcc 15.2，RelWithDebInfo）
- 产物：`build/03-components/ComponentGallery` 约 15 MB（RelWithDebInfo，含调试符号）
- 代码量：11 个 QML 文件 + `main.cpp` 共 935 行
- 静态检查：`ComponentGallery_qmllint` 零警告
- 运行时：`QT_QPA_PLATFORM=offscreen` 启动无 QML 警告
- 组件复用实测：`CopyTest` 最小工程（Theme + StatusLed + Toast）构建/`qmllint`/运行全通过
- 帧率 / 内存：未在真实显示环境测

## 下周要补的债

- 扩展练习未做（ghost 变体、Toast 队列、密码框/flat 卡、SegmentedControl、字体图标、`\qmlproperty` 文档），可选；
- 主题切换可加颜色过渡动画（可选，注意成本）；
- `ConfirmDialog` 复制依赖 `AppButton` + `Theme`，后续若要单文件复制可把 AppButton 内联或提供主题注入接口；
- `Main.qml` 主题 Switch 的 `checked` 绑定点击后会断（目前只有它改 Theme，保持一致；多入口时改 `Binding`）；
- 尚未 push（本地领先）；`p3-done` tag 已打；
- 第 4 周进入阶段 B：P4 设备列表（假数据，`ListView` / `TableView` / delegate / 代理模型）。
