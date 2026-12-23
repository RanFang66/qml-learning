# 第 3 周 · 组件库与主题：知识点与面试高频问答

- 项目：`projects/03-components/`（P3 组件库与主题 / ComponentGallery）
- 配套阅读：`projects/03-components/03-components实现指导.html`、`projects/03-components/README.md`
- 复盘笔记：`docs/notes/week-03.md`
- 基准版本：Qt 6.12.1（文中「实测」均在本机 Qt 6.12.1 上跑过）

---

## 0. 知识地图

| 概念 | 一句话 | 项目里的落点 |
|---|---|---|
| Controls 定制 | Control 不直接画，委托给 `background` / `contentItem` / `indicator` / `handle` | AppButton、IconButton、LabeledField、ConfirmDialog |
| 控件状态 | 配色随 `enabled / down / hovered / checked / visualFocus` 变 | AppButton、IconButton |
| `hoverEnabled` | Button 默认不接收悬停，`hovered` 恒 false | AppButton、IconButton |
| `ButtonGroup` + `checkable/checked` | 互斥单选按钮组 | GalleryPage「ButtonGroup (Exclusive)」 |
| `required property` | 必填项写进 API，漏传检查期/运行期报错 | 8 个组件的必填参数 |
| `property alias` | 对外属性直接转发到内部对象属性 | `LabeledField.text → field.text` |
| `default property alias` | 花括号里的子项自动进入内部容器 | `Card.content → body.data` |
| 对外 `signal` | 语义化事件，不把内部控件细节暴露给调用方 | `accepted()`、`confirmed()`、`canceled()` |
| QML 单例 `Theme` | 模块内唯一主题对象：dark/light + token | `Theme.qml`（`pragma Singleton` + `QT_QML_SINGLETON_TYPE`） |
| 主题绑定 | token 是 `dark ? 深 : 浅` 的只读绑定，切换自动传播 | 所有组件的 `Theme.color*` |
| `RESOURCES` / `qrc:` | 非 QML 资源嵌入模块并引用 | `assets/icons/gear.svg` |
| `FontLoader` + `Text` | 字体图标（加载字体后按字形显示、可随主题着色） | 知识点（可选方案） |
| `Dialog` 定制 | `background` / `contentItem` / `footer` + 自定义信号 | ConfirmDialog |
| 可复用 Toast | 不自带定位，`show(message, level)` + `Timer.restart()` | Toast |
| 对比度 | 文字/背景 ≥ 4.5:1（WCAG AA） | Theme 调色板、Toast 背景 |
| 组件文档 | 顶部 `/*! ... */` 写清 API | 每个组件文件顶部 |

---

## 1. 核心知识点

### 1.1 Qt Quick Controls 的定制模型

`Button`、`TextField`、`ItemDelegate`、`Dialog` 等都是 `Control`，自己不直接绘制，而是委托给可替换的子项：

| 子项 | 作用 | 典型控件 |
|---|---|---|
| `background` | 背景 / 边框 | Button、TextField、ItemDelegate、Dialog |
| `contentItem` | 内容（文字 / 图标 / 输入区） | Button、TextField、ItemDelegate |
| `indicator` | 指示器（勾选、开关状态） | CheckBox、Switch、RadioButton |
| `handle` | 手柄 | Slider、ScrollBar |

所以「改样式」= 覆盖这些子项 + 根据控件状态属性决定颜色。另一种方式是覆盖 `palette`（`palette.text`、`palette.highlightedText`、`palette.highlight` 等），但 Basic 等风格内部是否读取 palette 由风格实现决定，可控性不如直接覆盖子项。

### 1.2 控件状态属性

| 属性 | 含义 | 要点 |
|---|---|---|
| `enabled` | 是否可用 | 禁用时不只改文字，背景也要降透明度/变灰 |
| `down` / `pressed` | 按下中 | `down` 表示「按住」；`pressed` 为 true 期间也包含按下中 |
| `hovered` | 悬停中 | **需要 `hoverEnabled: true`**，否则默认恒 false |
| `checked` | 可选中按钮的选中态 | 配 `checkable: true`、`ButtonGroup` 使用 |
| `visualFocus` | 键盘焦点（Tab 达到） | 用于画焦点框；鼠标点击不会触发 |
| `activeFocus` | 当前是否真正持有键盘焦点 | `focus` 是请求，`activeFocus` 是事实 |

优先级示例（AppButton background）：

```qml
color: !root.enabled ? Theme.colorSurfacePressed
     : (root.down || root.checked) ? root.pressColor
     : root.hovered ? root.hoverColor
     : root.baseColor
opacity: root.enabled ? 1.0 : Theme.disabledOpacity
```

### 1.3 组件 API 设计四件套

| 写法 | 作用 | 示例 |
|---|---|---|
| `required property` | 强制实例化时传值；漏传 qmllint `[required]`、运行期 `Required property ... was not initialized` | `required property string label`、`required property bool online` |
| `property alias` | 把对外属性直接映射到内部对象属性，不复制状态 | `property alias text: field.text` |
| `default property alias` | 把花括号里写的子项重定向到内部容器 | `default property alias content: body.data` |
| `signal` | 对外语义化事件；内部先发信号再收尾（如 close） | `signal accepted()`、`signal confirmed()`、`signal canceled()` |

配合约定：

- 组件不引用外部页面/窗口的 id；可以依赖 `Theme`（并明确写出，如 ConfirmDialog 还依赖 AppButton）；
- 顶部用 `/*! \qmltype ... \brief ... \b API \list ... \endlist */` 写清必填项、属性、信号、方法；
- 选择「继承控件」还是「组合控件」：需要控件行为/状态（按下、焦点、checkable）时继承 `Button`/`Dialog`；纯展示容器用 `Item`/`Rectangle`/`ColumnLayout`（Card、SectionHeader、StatusLed）。

### 1.4 QML 单例与 Theme

- `Theme.qml` 首行 `pragma Singleton`，并在 CMake 里 `set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)`，生成 qmldir 的 `singleton Theme 1.0 qml/Theme.qml`；
- 所有 token 用 `readonly property`，唯一可写的是 `property bool dark`；
- 颜色 token 是 `dark ? "#..." : "#..."` 的绑定；组件颜色再绑定 token —— 改一个 `Theme.dark` 全部重算，无需重启；
- 注意对比度：浅色/深色的 `colorOnAccent`、`colorOnDanger` 分别选深/浅字；Toast 三个级别底色都选深色（`#1d4ed8` / `#b45309` / `#b91c1c`）配白字，对比度 ≥ 5:1（WCAG AA ≥ 4.5:1）；
- `Qt.transparent` 在 Qt 6.12 的 `qmllint` 里会报 `Member "transparent" not found on type "QtObject" [missing-property]`，所以加 `colorTransparent: "transparent"` token。

### 1.5 资源嵌入：`QML_FILES` vs `RESOURCES`

| 项 | 用途 | 引用方式 |
|---|---|---|
| `QML_FILES` | QML 文件（类型注册、qmlcachegen） | 模块内直接按类型名/文件名使用 |
| `RESOURCES` | 非 QML 资源（SVG/PNG/字体/JSON） | `qrc:/qt/qml/<模块 URI>/<相对路径>` |

`assets/icons/gear.svg` → `qrc:/qt/qml/ComponentGallery/assets/icons/gear.svg`；`Image` 的 SVG 会按 `sourceSize` 栅格化，需要 Qt 安装带 SVG image format 插件。字体图标：字体文件同样放 `RESOURCES`，`FontLoader { id: f; source: "qrc:/..." }`，`Text { text: "\ue..."; font.family: f.name; color: Theme.colorText }`。

### 1.6 Dialog 与 Toast 的可复用设计

- `ConfirmDialog` 继承 `Dialog`：`required property string message`，`title` 用继承的（不能重复声明同名属性）；覆盖 `background` / `contentItem` / `footer`，`standardButtons: Dialog.NoButton`；footer 用 `RowLayout` + `Item { Layout.fillWidth: true }` 把按钮推到右侧；信号 `confirmed()` / `canceled()` 先发出再 `close()`；`x/y` 按 `parent`（overlay）尺寸居中（Popup 不是 Item，不用 anchors 居中）；
- `Toast` 继承 `Rectangle`：不自己写 anchors，由使用方定位；`show(message, level)` 设置文本、`opacity = 1`、`hideTimer.restart()`；`level` 绑定背景色；`visible: opacity > 0` + `Behavior on opacity` 淡入淡出；文本宽度受 `Theme.toastMaxWidth` 限制并 `elide`；`z: 100`；
- 这两类 floating 组件不要放进 `Column`/`Layout` 里再写 anchors（会报 `Cannot specify top, bottom, ... anchors for items inside Column`），应作为页面/窗口的直接子项。

### 1.7 可复用性的验证方式

- 组件只引用 `Theme`（和可选的 `AppButton` 等显式依赖），不引用 GalleryPage / Main 的 id；
- 验证：新建一个最小工程（不同 URI），只复制 `Theme.qml` + 组件文件，加一个最小的 `Main.qml`，`cmake` 构建 + `qmllint` + 运行无警告即通过（本项目实测 Theme + StatusLed + Toast 通过，`ConfirmDialog` 需加 `AppButton.qml`）。

---

## 2. 面试高频问答

### Q1. Qt Quick Controls 里 `Button` / `ItemDelegate` 为什么没有 `color` 属性？怎么定制样式？

**30 秒回答**：它们是 Control，不直接绘制内容，而是委托给可替换子项：`background` 负责背景/边框，`contentItem` 负责内容（文字/图标），部分控件还有 `indicator`、`handle`。定制方式是覆盖这些子项并按控件状态属性（`enabled/down/hovered/checked/visualFocus`）绑颜色；也可以覆盖 `palette`（`text/highlightedText/highlight`），但依赖风格实现，可控性较差。

**追问 / 加分点**：
- `hovered` 默认不工作，需要 `hoverEnabled: true`；
- `visualFocus` 只在键盘（Tab）导航时显示，用来画焦点框；鼠标点击不显示；
- 用 `ButtonGroup` + `checkable` 时，选中按钮 `checked` 会一直为 true，背景配色要把 `checked` 也处理掉。

### Q2. `required property`、`property alias`、`default property alias` 分别解决什么问题？

**30 秒回答**：`required property` 强制实例化时赋值，漏传时 qmllint 报 `[required]`、运行期报 `Required property ... was not initialized`，让组件 API 自文档化；`property alias` 把对外属性直接映射到内部对象属性（如 `text → field.text`），不复制状态、读写直达；`default property alias` 把花括号里直接写的子项重定向到内部容器（如 `Card.content → body.data`），用来做容器型组件。

**追问**：
- 为什么不用普通 property + 绑定转发？只读绑定无法让外部赋值改到内部控件，且多一层状态；
- 容器型组件还有别的做法吗？用 `property list<Item> content` 或暴露 `Row/Column` 的 `data`；`default property alias` 最简洁。

### Q3. 什么是 QML 单例？需要满足哪两个条件？主题为什么用单例？

**30 秒回答**：QML 单例是模块内唯一的对象实例，任何 QML 文件可以直接按类型名访问（如 `Theme.colorText`）。需要：① 文件首行 `pragma Singleton`；② CMake/构建系统声明 `QT_QML_SINGLETON_TYPE TRUE`（qmldir 里出现 `singleton` 行）。主题、常量、配置用单例最合适：一处定义、全局只读访问、改一处所有绑定自动更新。只写 pragma 会报 `Type Theme not declared as singleton in qmldir` 和一堆 `missing-property`。

### Q4. 主题切换为什么能一次让整个界面变色？什么情况下某些元素不变？

**30 秒回答**：`Theme.dark` 是单例里的普通属性，所有颜色 token 是 `dark ? 深色 : 浅色` 的 `readonly property` 绑定；组件颜色属性又绑定到 token。`Theme.dark` 变化 → token 重算 → 依赖 token 的属性重算（QML 绑定依赖追踪）。某处不变通常是：写了字面颜色、把颜色赋成了固定值导致绑定被断（赋值杀绑定）、或者用了不随主题变化的 palette/系统颜色。

**追问**：主题切换要不要加动画？一般不做（颜色渐变动画对性能和复杂度都不划算），瞬时切换即可，靠组件颜色统一来保证一致。

### Q5. 交互控件（Switch）和状态属性的双向同步为什么容易出问题？

**30 秒回答**：控件点击时会命令式写入自己的属性（如 `checked`），会断开该属性的绑定。常见模式：`checked: Theme.dark`（初始同步）+ `onToggled: Theme.dark = checked`（用户操作回写）。不要同时写 `onClicked` 和 `onToggled`（两个信号都触发，逻辑依赖顺序）；如果有多个入口都能改同一个状态，用 `Binding` 元素或单一数据源统一驱动。

### Q6. `ButtonGroup` 怎么用？互斥和选中样式要注意什么？

**30 秒回答**：按钮设 `checkable: true`，通过附加属性 `ButtonGroup.group: groupId` 加入组；`ButtonGroup { exclusive: true }`（默认即互斥）保证最多一个选中；可用 `checkedButton` 或按钮 `checked` 查当前项。自定义 background 时如果只看 `down`，松手后看不出哪项被选中，必须把 `checked` 也纳入配色。

### Q7. 资源怎么嵌入 QML 模块？`QML_FILES` 和 `RESOURCES` 区别？SVG/字体图标怎么处理？

**30 秒回答**：`QML_FILES` 放 QML 文件（参与类型注册/qmlcachegen）；`RESOURCES` 放非 QML 资源（SVG、PNG、字体等），嵌入模块后引用路径是 `qrc:/qt/qml/<模块 URI>/<相对路径>`。Image 加载 SVG 时按 `sourceSize` 栅格化，需要 Qt 带 SVG image format 插件。字体图标用 `FontLoader` 加载字体（同样放 `RESOURCES`），`Text` 设置 `font.family: loader.name`，颜色用 `Theme.color*`，可随主题变色。

### Q8. 自定义 `Dialog` 有哪些 API 可以定制？为什么不能重新声明 `title`？

**30 秒回答**：Dialog 继承 Popup，可覆盖 `background`、`contentItem`、`footer`，设置 `standardButtons: Dialog.NoButton` 后自己摆按钮；`modal: true`；`title` 是 Dialog 已有的属性，直接给调用方赋值即可，不能再次 `required property string title`（会属性重名/覆盖失败）。按钮应复用 `AppButton`，信号用自定义 `confirmed()` / `canceled()`，先发信号再 `close()`；Popup 不是 Item，居中靠 `x/y` 计算（`(parent.width - width)/2`），不能用 anchors。

### Q9. 可复用 Toast 组件怎么设计？为什么用 `Timer.restart()`？

**30 秒回答**：Toast 不自己写 anchors（避免假设父容器），由调用方用 anchors 放到页面底部居中；对外只暴露 `show(message, level)`；`level` 绑定背景色（info/warn/error 三种深色底 + 白字保证对比度）；`opacity` + `visible: opacity > 0` + `Behavior on opacity` 做淡入淡出；`Timer` 到点把 opacity 置 0。`restart()` 而不是 `start()`：连续触发时重置计时，否则旧的 Timer 到点会把新消息提前隐藏；文本宽度受 `toastMaxWidth` 限制并 `elide`。

**追问**：Toast 能不能放在 `Column` 里？不行——anchors 对布局子项是未定义行为/直接警告，floating 组件应作为页面/窗口直接子项。

### Q10. 为什么说「主题配色要讲对比度」？怎样选色？

**30 秒回答**：可读性要求文字与背景对比度 ≥ 4.5:1（WCAG AA）。常见做法：浅色主题用深字浅底、深色主题用浅字深底；主色按钮在深浅主题下分别用白字/深字（`colorOnAccent` 随主题切换）；彩色底（Toast 的 info/warn/error）选足够深的底色配白字。第 2 周曾出现蓝底深字只有 2.84:1 的问题，这周改成深色底 + 白字，三个级别都 ≥ 5:1。

### Q11. 怎么保证组件「复制到新工程能直接用」？

**30 秒回答**：组件不要引用外部页面/窗口的 id，依赖只保留显式的（Theme，以及像 ConfirmDialog 依赖 AppButton 这种可写明的依赖），API 用 `required property` 与 `signal` 自描述，资源路径按模块 URI 声明。验证时新建一个不同 URI 的最小工程，只复制 `Theme.qml` + 组件文件 + 最小 `Main.qml`，构建 + `qmllint` + 运行无警告即算通过。

### Q12. 什么情况下该继承控件，什么情况下用组合/容器？

**30 秒回答**：需要控件自带行为/状态（按下、悬停、checkable、焦点、键盘）时继承 `Button` / `Dialog` 并覆盖 `background` / `contentItem` / `footer`；只是展示容器或布局（Card、SectionHeader、StatusLed、Toast）用 `Item` / `Rectangle` / `ColumnLayout` 组合，再配合 `default property alias` 支持子项。统一原则：对外只暴露语义 API，不泄露内部实现细节。

---

## 3. 自测清单（合上文档能答）

- [ ] 能说出 Control 的 `background` / `contentItem` / `indicator` / `handle` 分别负责什么，以及两种改样式方式。
- [ ] 能说出 `hovered` 要 `hoverEnabled: true`，`visualFocus` 与 `activeFocus` 的区别。
- [ ] 能区分 `required property`、`property alias`、`default property alias`、`signal` 的用途，并能各举一个本项目例子。
- [ ] 能说出 QML 单例的两个必要条件，以及主题切换全页变色的绑定链路。
- [ ] 能说出 `QML_FILES` 与 `RESOURCES` 的区别、`qrc:/qt/qml/<URI>/...` 路径规则、FontLoader 字体图标的用法。
- [ ] 能说出自定义 Dialog 的定制点、信号模式和为什么不能重复声明 `title`。
- [ ] 能说出 Toast 为什么用 `restart()`、为什么不能放进 Column/Layout。
- [ ] 能说出对比度 4.5:1 的要求和本项目三档 Toast 背景色的选择。
- [ ] 能说出如何验证组件的「可复制复用」。

---

## 4. 延伸阅读（本机 Qt 6.12.1 文档）

`/opt/Qt/Docs/Qt-6.12.1/`：

- `qtquickcontrols/qtquickcontrols-customize.html` —— Customizing Qt Quick Controls（background/contentItem/indicator/handle）
- `qtquickcontrols/qtquickcontrols-styles.html` —— Styles
- `qtquickcontrols/qml-qtquick-controls-abstractbutton.html` —— `hoverEnabled`、`down`、`checked`、`visualFocus`、`clicked`
- `qtquickcontrols/qml-qtquick-controls-button.html` —— Button
- `qtquickcontrols/qml-qtquick-controls-buttongroup.html` —— ButtonGroup 与 `ButtonGroup.group`
- `qtquickcontrols/qml-qtquick-controls-textfield.html` —— TextField（placeholderTextColor、selectionColor 等）
- `qtquickcontrols/qml-qtquick-controls-dialog.html` —— Dialog 与 Popup
- `qtquickcontrols/qml-qtquick-controls-switch.html` —— Switch
- `qtquickcontrols/qquickstyle.html` —— QQuickStyle（Basic 风格）
- `qtqml/qml-singleton.html` —— QML 单例（`pragma Singleton`）
- `qtqml/cmake-source-file-property-qt-qml-singleton-type.html` —— `QT_QML_SINGLETON_TYPE`
- `qtqml/qt-add-qml-module.html` —— `qt_add_qml_module`（`QML_FILES` / `RESOURCES`）
- `qtquick/qml-qtquick-fontloader.html` —— FontLoader
- `qtquick/qml-qtquick-text.html` —— Text（`font`、`elide`）

项目内：

- `projects/03-components/03-components实现指导.html` 第 3~11 步、第 12 节 qmllint、第 13 节验收清单、第 14 节排错与自测
- `projects/03-components/README.md` 组件 API 速查表与验收记录
- 第 1~2 周：`docs/interview/week-01.md`（绑定/赋值杀绑定/生命周期）、`docs/interview/week-02.md`（布局/焦点/快捷键/高 DPI）
