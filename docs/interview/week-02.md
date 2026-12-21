# 第 2 周 · 布局、自适应与交互外壳：知识点与面试高频问答

- 项目：`projects/02-shell/`（P2 响应式设备仪表盘外壳 / DashboardShell）
- 配套阅读：`projects/02-shell/02-shell实现指导.html`、`README.md`
- 复盘笔记：`docs/notes/week-02.md`
- 基准版本：Qt 6.12.1（文中「实测」均在本机 Qt 6.12.1 上跑过）

---

## 0. 知识地图

| 概念 | 一句话 | 项目里的落点 |
|---|---|---|
| `anchors` | 相对 parent / 兄弟的边锚定 | 页面根 `anchors.fill: parent`、Toast 居中、侧栏分割线 |
| `QtQuick.Layouts` | 由父布局分配子项空间 | `RowLayout` / `ColumnLayout` / `GridLayout`、`Layout.fillWidth` / `preferredWidth` |
| `width` / `implicitWidth` / `Layout.preferredWidth` | 最终尺寸 / 自然尺寸 / 给布局的首选尺寸 | `StatCard.implicitHeight`、侧栏 `Layout.preferredWidth`、StatusLed |
| `ApplicationWindow` | 带 `header` / `footer` / `contentItem` 的窗口 | Main.qml：ToolBar 状态栏 + 页脚 + 中间内容区 |
| 响应式断点 | 按可用宽度切换布局 | `compact: width < 900`（侧栏 ↔ Drawer）、`logTableBreakpoint` 780（日志两行） |
| `Drawer` / `ToolBar` | 浮动抽屉与顶部工具栏 | 窄屏导航、☰ 按钮、状态栏 |
| `StackView` | 页面栈与切换过渡 | 四个页面 `replaceCurrentItem`，`depth` 恒为 1 |
| `Shortcut` | 窗口级快捷键，不依赖焦点 | Ctrl+1~4 切页、F1 帮助 |
| `Keys` / 焦点 / `FocusScope` | 局部按键处理，需要 activeFocus | DevicesPage 搜索框 Enter/Esc、NavList ↑/↓ |
| `Screen` / 高 DPI | Qt 6 默认高 DPI，逻辑像素编程 | `Screen.width/height/devicePixelRatio` 显示在概览页 |
| `TextMetrics` / `FontLoader` | 量文字、算省略；加载字体 | 概览页 TextMetrics 卡片、省略文本 |
| QML 单例 | 模块内唯一对象，放主题/常量 | `UiConst.qml`（`pragma Singleton` + `QT_QML_SINGLETON_TYPE`） |
| Controls 定制 | Control 无 `color`，靠 `contentItem` / `background` / `palette` | NavList 深色侧栏文字与高亮、Toast 颜色 |

---

## 1. 核心知识点

### 1.1 三种尺寸概念：`width` / `implicitWidth` / `Layout.preferredWidth`

| 概念 | 谁设置 | 含义 | 场景 |
|---|---|---|---|
| `width` / `height` | 布局系统或手动 | 最终实际几何 | 普通 Item、绝对定位 |
| `implicitWidth` / `implicitHeight` | 控件自己 | 「没人管我时我想要的尺寸」，外部约束前的默认值 | Button 按文字算宽、StatusLed 的 12×12 |
| `Layout.preferredWidth` | Layout 的子项上 | 给父布局的「首选尺寸」，可能被压缩/拉伸 | 侧栏宽度、label 固定列宽 |
| `Layout.fillWidth` / `fillHeight` | Layout 的子项上 | 是否吃掉剩余空间 | 内容区、输入框 |
| `Layout.minimum/maximumWidth` | Layout 的子项上 | 分配时的上下限 | 防止侧栏被挤没 |

**Layout 的分配顺序**：先满足 `minimum/maximum` 约束 → 看 `Layout.preferredWidth`（没设置就用 `implicitWidth`）→ 剩余空间按 `fillWidth` 分配 → 最后把结果写进子项的 `width`。所以 **Layout 子项上直接写 `width` 会被覆盖**；`implicitWidth` 是组件自己的建议，`Layout.preferredWidth` 是父布局对子项的要求。

### 1.2 `anchors` 规则与使用边界

| 写法 | 含义 |
|---|---|
| `anchors.left/right/top/bottom: other.xxx` | 边对边锚定（只能锚到 parent 或兄弟项） |
| `anchors.leftMargin` 等 / `anchors.margins` | 锚定后的边距 |
| `anchors.fill: parent` | 四边都锚到 parent |
| `anchors.centerIn: parent` | 水平 + 垂直居中（不能与 left/right/top/bottom 同用） |
| `anchors.horizontalCenter / verticalCenter` | 单轴居中 |

三条边界：

1. **Layout 子项不要用 anchors**（包括 `anchors.fill: parent`）——运行时报 `Detected anchors on an item that is managed by a layout. This is undefined behavior; use Layout.alignment instead.`；
2. **同一轴不能同时用 anchors 和 `width`/`height`**（如同时 `anchors.left/right` 和 `width: 200`）；
3. 锚定目标只能是父项或兄弟项（通过 `id` 引用）。

### 1.3 `ApplicationWindow` 的三段式

- `header`：顶部区域（通常 `ToolBar`），宽度自动等于窗口宽；`footer`：底部区域；其余直接写在 `ApplicationWindow` 花括号里的可视子项进入 `contentItem`，位于 header 与 footer 之间；
- 直接子项的 `parent` 是 `contentItem` 而不是窗口本身（所以 Toast 的 `anchors.bottom: parent.bottom` 是内容区底部，不盖住页脚）；
- `Drawer`、`Dialog` 是 Popup，浮在窗口 overlay 之上，不参与 `RowLayout` 布局。

### 1.4 响应式外壳与断点

```qml
readonly property bool compact: width < UiConst.compactBreakpoint   // 900
```

- 用**窗口/内容宽度**而不是 `Screen.width`：响应式关心的是当前窗口能放多宽；
- 侧栏：`visible: !root.compact; Layout.preferredWidth: root.compact ? 0 : UiConst.sidebarWidth`；
- 窄屏用 `Drawer` + `interactive: root.compact`；`onCompactChanged` 里窗口拉宽时自动 `drawer.close()`；
- **二级断点要验证可达性**：本工程最小窗口 720、宽屏有 200px 侧栏 → 页面宽度最小 700（窗口 900 时）；最初日志页断点 520 永远不触发，改成 780 后才可达。注意断点附近页宽会非单调（窗口 900 页宽 700 比窗口 800 页宽 800 更窄，因为侧栏在 900 切换）。

### 1.5 `Drawer` / `ToolBar` / `StackView`

- `Drawer`：Popup 类型，默认从左边缘滑出；`width/height` 自定义，`interactive` 控制边缘拖拽，`open()/close()`，`background` 自绘背景；`onOpened` 适合给内部内容 `forceActiveFocus()`；
- `ToolBar`：`header` 常用容器，`background` 可替换为自定义 Rectangle；
- `StackView`：
  - `push(item)` 压栈（depth+1）、`pop()` 弹栈、`replaceCurrentItem(component)`（Qt 6.7+，旧写法 `replace(item)`）替换当前页且 depth 不变；
  - 页面用 `Component { id: xxx; Page {} }` 包装，切换时创建新实例、销毁旧实例；
  - `pushEnter/Exit`、`popEnter/Exit`、`replaceEnter/Exit` 是 `Transition`；`StackView.Immediate` 跳过动画；
  - 一级页签导航用 `replaceCurrentItem`，避免 push 让栈无限增长。

### 1.6 `Shortcut`、`Keys`、焦点与 `FocusScope`

| 概念 | 含义 |
|---|---|
| `Shortcut` | 窗口级快捷键（`sequence: "Ctrl+1"`、`"F1"`），不依赖焦点；还支持 `StandardKey` |
| `Keys`（附加类型） | 挂在 Item 上；只有该 Item 是 `activeFocusItem` 时才收到按键；未 `accepted` 的按键会**向上冒泡**到父项的 `Keys`（实测） |
| `Keys.onUpPressed` / `onDownPressed` | 现成的方向键处理器，最简单；`onPressed: function(event)` 里 `event` 是 `QKeyEvent`：`event.key === Qt.Key_Up`（`Qt.Key_Up == 16777235`）、`event.modifiers`、`event.accepted` |
| `focus` | 「如果所在作用域拿到焦点，我要不要成为焦点项」 |
| `activeFocus` | 当前是否真的持有键盘焦点（同一时刻窗口里只有一个） |
| `FocusScope` | 焦点作用域边界，内部有自己的 `focusItem`；StackView 页面、独立 `Component` 通常是 FocusScope |
| `forceActiveFocus()` | 立即把焦点给到指定项 |
| 调试 | `Window.activeFocusItem` 看当前焦点是谁 |

### 1.7 高 DPI、`Screen`、`TextMetrics`、`FontLoader`

- Qt 6 **默认启用高 DPI 缩放**，不需要 `AA_EnableHighDpiScaling`；QML 中尺寸/字号都是逻辑像素；`Screen.devicePixelRatio` 只用于显示/调试，不要手动乘系数；位图用 `@2x` 或 SVG；
- `Screen` 来自 `import QtQuick`：`Screen.width/height/devicePixelRatio`；
- `TextMetrics`：`advanceWidth`（行宽）、`boundingRect`（墨迹包围盒）、`elide` + `elideWidth` → `elidedText`；使用时要把 `font` 配好；
- `Label/Text` 的 `elide: Text.ElideRight` 需要宽度受限（如 `Layout.fillWidth: true`）；
- `FontLoader { source: "qrc:/fonts/..." }` + `font.family: loader.name`；字体文件通过 `qt_add_qml_module(... RESOURCES ...)` 打包。

### 1.8 QML 单例与主题 token

- `UiConst.qml` 第一行 `pragma Singleton`，且 `CMakeLists.txt` 要 `set_source_files_properties(qml/UiConst.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)`，生成的 qmldir 才有 `singleton UiConst`；
- 全是 `readonly property`，外部只读；所有间距/字号/颜色/尺寸从常量取；
- 颜色按语义分组（Surface / Text / Border / Accent / Status），为第 3 周 `Theme.qml` 切换深浅色做准备；
- 对比度意识：文字与背景对比度建议 ≥ 4.5:1（WCAG AA）；实测 `colorText` 深字在 `colorInfo` 蓝底上只有 2.84:1，在 `colorError` 上 3.97:1。

### 1.9 Controls 定制：`ItemDelegate` 为什么没有 `color`

`ItemDelegate`、`Button` 等都是 Control（不是 Text），文字由 `contentItem` 绘制。Basic 风格的 `ItemDelegate` 内部是：

```qml
contentItem: IconLabel {
    text: control.text
    color: control.highlighted ? control.palette.highlightedText : control.palette.text
}
background: Rectangle {
    visible: control.down || control.highlighted || control.visualFocus
    ...
}
```

改色两种方式：

1. **覆盖 `contentItem` / `background`**（更可控）：内容用 `Text`，`text: item.text`、`font: item.font`、`color: ...`、`elide`、`verticalAlignment`；背景用 `Rectangle` 按 `highlighted` 设色；
2. **覆盖 `palette`**：`palette.text` / `palette.highlightedText` / `palette.highlight`，依赖当前风格用 palette 取色（Basic 可用）。

### 1.10 交互控件与状态绑定

- 交互控件会**命令式写自己的属性**（Switch 内部点击会写 `checked`），绑定会被断开；
- 推荐：`checked: root.deviceOnline`（初始同步）+ `onToggled: root.deviceOnline = checked`（用户操作回写）；**不要同时写 `onToggled` 和 `onClicked`**，两个信号都会触发，会让逻辑靠信号顺序碰巧正确；
- 页面/子组件通过 `signal` 通知父级（如 `LogsPage.logsCleared`），不直接改父状态；父级在 `Component { LogsPage { onLogsCleared: ... } }` 里连接。

---

## 2. 面试高频问答

### Q1. `width`、`implicitWidth`、`Layout.preferredWidth` 的区别？

**30 秒回答**：`width` 是最终尺寸；`implicitWidth` 是控件自己算出的自然尺寸（如 Button 按文字算），没有外部约束时作为默认值；`Layout.preferredWidth` 是 Layout 子项给父布局的首选尺寸。Layout 分配空间时先看 `Layout.minimum/maximum` 限制，再看 `Layout.preferredWidth`（没有就用 `implicitWidth`），按 `fillWidth` 分剩余空间，最后写入子项的 `width`。所以 Layout 子项直接写 `width` 会被覆盖。

**追问**：为什么自定义组件要设置 `implicitWidth/Height`？——这样它放进 Layout 时，布局能用它的自然尺寸，而不是 0 或写死 width。StatusLed 就是 `implicitWidth/Height: UiConst.spacingM`。

### Q2. `anchors` 和 Layout 能混用吗？为什么要禁止？

**30 秒回答**：不能。Layout（RowLayout/ColumnLayout/GridLayout）会自己设置子项的 x/y/width/height，anchors 再定位就冲突，运行时报 `Detected anchors on an item that is managed by a layout`。Layout 子项应改用 `Layout.fillWidth/fillHeight`、`Layout.alignment`、`Layout.preferredWidth`、`Layout.margins`。anchors 只用于父级是普通 Item 的场合。

**anchors 的规则**：只能锚到 parent 或兄弟项；同一轴不要同时 anchors + width/height；`fill` 等价四边锚定，`centerIn` 不能和四边锚同用。

### Q3. `ApplicationWindow` 的 `header` / `footer` / `contentItem` 是什么关系？

**30 秒回答**：`header` 在顶部、`footer` 在底部，宽度自动撑满窗口；直接写在 `ApplicationWindow` 里的可视子项进入 `contentItem`，高度自动是窗口高减去 header/footer。直接子项的 `parent` 是 `contentItem` 不是窗口。`Drawer`、`Dialog` 是 Popup，浮在 overlay 之上，不参与布局。

### Q4. 响应式布局怎么设计断点？有什么坑？

**30 秒回答**：断点基于**窗口或容器的实际可用宽度**（绑定 `width`），不是 `Screen.width`。先想好宽/窄两种形态（如侧栏固定 ↔ Drawer），再用一个布尔属性驱动 `visible` / 宽度 / 是否可交互。坑有两个：①页面内二级断点必须验证可达性——本工程最小窗口 720、宽屏侧栏 200，页面最小宽 700，之前设 520 的日志断点永远不触发；②侧栏的显示/隐藏在断点附近会让内容宽度非单调（窗口 900 内容 700，比窗口 800 内容 800 更窄），要在多个尺寸实测。

### Q5. `StackView` 的 `push` / `pop` / `replaceCurrentItem` 怎么选？切换动画怎么写？

**30 秒回答**：`push` 压栈（用于进详情，可以返回），`pop` 返回上一页；一级页签导航用 `replaceCurrentItem`（Qt 6.7+，旧写法 `replace`），替换当前页且栈深度保持 1，避免越切越深。页面用 `Component { id: xxx; Page {} }` 包装；过渡用 `pushEnter/pushExit`、`popEnter/popExit`、`replaceEnter/replaceExit` 的 `Transition`（`NumberAnimation` 改 opacity/位置），传 `StackView.Immediate` 可跳过动画。

**实测**：切页 `depth == 1`；Exit 动画要 `from: 1.0 → to: 0.0`（写成 `0→1` 会闪）。

### Q6. `Shortcut` 和 `Keys` 有什么区别？`Keys` 什么时候不生效？

**30 秒回答**：`Shortcut` 是窗口级快捷键，不依赖焦点，只要所在窗口激活且 Shortcut 可用就触发（适合全局快捷键 Ctrl+1、F1）。`Keys` 是附加到 Item 上的按键处理器，只有该 Item 拥有 `activeFocus` 时才收到事件；如果它不接受事件，按键会向上冒泡到父项的 `Keys`。所以 `Keys` 适合输入框的 Esc/回车、列表的方向键等局部行为。

**坑**：`Keys.onPressed: function(event)` 里 `event` 是 `QKeyEvent`，判断用 `event.key === Qt.Key_Up`，不是 `event === Keys.upPressed`（那是信号）；`Keys.upPressed` 信号可以直接写成 `Keys.onUpPressed:`；`event.accepted = true` 只对处理过的键设置，否则会吞掉 Tab 等；如果元素没有焦点或焦点被输入框抢走，`Keys` 不会触发——需要 `forceActiveFocus()`、`activeFocusOnTab` 或改用 `Shortcut`。

### Q7. `focus`、`activeFocus`、`FocusScope` 分别是什么？

**30 秒回答**：`focus` 是「如果所在焦点作用域拿到焦点，我要不要成为焦点项」（类似 default focus）；`activeFocus` 表示此刻真的持有键盘焦点，同一时刻窗口里只有一个；`FocusScope` 是焦点作用域边界，内部有自己的 `focusItem`，StackView 页面、独立组件通常就是 FocusScope。切换页面/弹窗时要处理焦点（如 `Drawer.onOpened: navList.forceActiveFocus()`），调试用 `Window.activeFocusItem` 看当前焦点是谁。

### Q8. 交互控件（Switch/Slider/CheckBox）怎么和状态属性保持同步？

**30 秒回答**：控件点击时会命令式改写自己的属性（如 `checked`），会断开绑定（第 1 周学的「赋值杀绑定」）。所以常用模式是：初始绑定 `checked: root.deviceOnline`，用户操作回写 `onToggled: root.deviceOnline = checked`。不要在 `onToggled` 和 `onClicked` 里各处理一次（两个信号都触发，逻辑会依赖顺序）；如果还需要外部状态变化持续推动控件，用 `Binding` 元素（`when` / `restoreMode`）而不是直接绑定。

### Q9. Qt 6 的高 DPI 还需要手动开启吗？QML 里该怎么写尺寸？

**30 秒回答**：不需要，Qt 6 默认启用高 DPI 缩放，Qt 5 时代的 `AA_EnableHighDpiScaling` 已废弃。QML 里所有尺寸和字号都是逻辑像素，系统按 `devicePixelRatio` 缩放；不要手动乘缩放系数，需要缩放比时读 `Screen.devicePixelRatio`（只用于显示/调试）；位图资源用 `@2x` 或多分辨率，矢量优先 SVG。

### Q10. `TextMetrics` 有什么用？文字省略怎么做？

**30 秒回答**：`TextMetrics` 用于计算文字排版尺寸：`advanceWidth` 是行宽、`boundingRect` 是墨迹包围盒；设置 `elide` + `elideWidth` 后 `elidedText` 是带省略号的文本。使用时要把 `font` 配好。界面里直接用 `Label { elide: Text.ElideRight; Layout.fillWidth: true }` 更常见，`TextMetrics` 适合需要提前算宽度/自定义裁剪的场景（如自适应列宽、导出文本）。

### Q11. QML 单例怎么声明？主题常量为什么用单例？

**30 秒回答**：QML 单例文件第一行 `pragma Singleton`，用 `qt_add_qml_module` 时还要 `set_source_files_properties(qml/UiConst.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)`，生成的 qmldir 里才会有 `singleton UiConst`；漏掉 CMake 那句会报 `Type UiConst not declared as singleton in qmldir` 和一堆 `missing-property`。单例在模块内只有一个实例，所有文件可直接写 `UiConst.spacingM`，属性用 `readonly property`；颜色按 Surface/Text/Border/Accent/Status 等语义分组，切换主题时替换单例内容即可（第 3 周 `Theme.qml`）。

### Q12. `ItemDelegate` / `Button` 为什么没有 `color` 属性？怎么改文字颜色？

**30 秒回答**：它们是 Control，不是 Text，文字由 `contentItem` 负责绘制；Basic 风格的 `ItemDelegate.contentItem` 是 `IconLabel`，颜色来自 `palette.text` / `palette.highlightedText`。改法：①覆盖 `contentItem` 为 `Text`（或 `Label`），自己绑 `text`/`font`/`color`/`elide`/`verticalAlignment`，并覆盖 `background` 控制高亮；②覆盖 `palette.text` / `palette.highlightedText`（依赖当前风格用 palette，Basic 可用）。深色侧栏项目里两种都要考虑对比度。

### Q13. 子页面怎么通知外壳（父组件）？为什么不用全局对象？

**30 秒回答**：子组件声明 `signal`（如 `LogsPage.logsCleared`），父级在实例化处连接（`LogsPage { onLogsCleared: ... }`）；数据通过 `property` / `required property` 往下传，事件通过 `signal` 往上抛，保持单向数据流、组件可复用。不要用 `setContextProperty` 堆全局对象（难测试、难复用、破坏模块边界），这是项目约定。

### Q14. 怎么选择 `anchors` 还是 Layout？嵌套布局要注意什么？

**30 秒回答**：简单的一层定位（子项贴边、填满、居中）用 anchors 更轻量、直观；需要随容器宽度按比例分配、换行/列数变化、自适应内容宽度的界面用 Layout（`RowLayout`/`ColumnLayout`/`GridLayout`，配合 `Layout.fillWidth/preferredWidth`）。不要在 Layout 子项上混用 anchors 或 width；不要过度嵌套多层 Layout（每个 Layout 都是一层 item + 布局计算），用 `Layout.fillWidth` 和合适的 `spacing` 代替空壳嵌套；`GridLayout` 的 `columns` 绑定到自身 `width` 可以做列数自适应（如 `< 520` 1 列，`< 820` 2 列，否则 3 列）。

---

## 3. 自测清单（合上文档能答）

- [ ] 能画出/说出 Layout 分配子项宽度的优先级，并解释为什么 Layout 子项写 `width` 无效。
- [ ] 能说出 anchors 的 3 条使用边界，以及 `anchors.fill: parent` 和 `Layout.fillWidth` 各自适用场景。
- [ ] 能说出 `ApplicationWindow` 的 header/footer/contentItem 关系，以及直接子项的 `parent` 是谁。
- [ ] 能解释响应式断点为什么基于窗口宽度、什么是「断点不可达」和「页宽非单调」，并举例。
- [ ] 能说出 `StackView` 的 push/pop/replaceCurrentItem 差异与三种 Transition 的名称。
- [ ] 能说出 `Shortcut` 与 `Keys` 的差别、`event.key` 与 `Keys.upPressed` 的区别、未接受的键是否会冒泡。
- [ ] 能说出 `focus` / `activeFocus` / `FocusScope` 的区别，知道怎么查 `Window.activeFocusItem`。
- [ ] 能解释交互控件为什么需要 `checked: ...` + `onToggled` 而不是 `onToggled` + `onClicked` 双写。
- [ ] 能说出 Qt 6 高 DPI 的默认行为，以及 `TextMetrics` 的 `advanceWidth` / `elidedText` 用途。
- [ ] 能说出 QML 单例的两个必要条件，以及 `ItemDelegate` 改文字颜色的两种方法。

---

## 4. 延伸阅读（本机 Qt 6.12.1 文档）

`/opt/Qt/Docs/Qt-6.12.1/`：

- `qtquick/qtquick-positioning-anchors.html` —— Anchors 完整规则
- `qtquick/qtquicklayouts-index.html`、`qtquick/qtquicklayouts-overview.html` —— Layouts 与 `Layout.*` 属性
- `qtquick/qtquick-positioning-layouts.html` —— 定位器与布局
- `qtquickcontrols/qml-qtquick-controls-applicationwindow.html` —— ApplicationWindow
- `qtquickcontrols/qml-qtquick-controls-drawer.html` —— Drawer
- `qtquickcontrols/qml-qtquick-controls-stackview.html` —— StackView 与过渡
- `qtquickcontrols/qml-qtquick-controls-toolbar.html` —— ToolBar
- `qtquick/qml-qtquick-shortcut.html` —— Shortcut
- `qtquick/qml-qtquick-textmetrics.html` —— TextMetrics
- `qtquick/qml-qtquick-screen.html` —— Screen 附加类型
- `qtquick/qml-qtquick-fontloader.html` —— FontLoader
- `qtdoc/highdpi.html` —— 高 DPI 总览
- `qtqml/qml-singleton.html` —— QML 单例
- `qtqml/cmake-source-file-property-qt-qml-singleton-type.html` —— `QT_QML_SINGLETON_TYPE`

项目内：

- `projects/02-shell/02-shell实现指导.html` 第 4~12 步、第 13 节验收清单、第 14 节排错手册
- `docs/notes/week-02.md` 本周复盘与踩坑记录
- 第 1 周：`docs/interview/week-01.md`（绑定、赋值杀绑定、`Binding`、生命周期）
