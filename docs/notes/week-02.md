# 第 2 周：响应式设备仪表盘外壳（P2 / DashboardShell）

- 项目：`projects/02-shell/`
- 日期：2026-12-16 ~ 2026-12-19
- 配套：`projects/02-shell/02-shell实现指导.html`、`projects/02-shell/README.md`、`docs/interview/week-02.md`

## 本周目标

- [x] 完成 P2 第 1~10 步：骨架、CMake/main、UiConst 单例、ApplicationWindow 三段式、anchors/响应式断点、侧栏与 Drawer、NavList、StackView、四个页面、状态栏与 Toast、快捷键与帮助对话框
- [x] 第 11~12 步：高 DPI / Screen / TextMetrics / FontLoader 认知；`DashboardShell_qmllint` 零警告
- [x] 5 个扩展练习（在线/离线切换、Toast 级别与页面信号、LogsPage 两行布局、NavList 键盘导航、UiConst 颜色语义分组）
- [x] 英文文案与 UI 瑕疵修正
- [x] 复盘笔记（本篇）+ 知识点/面试问答（`docs/interview/week-02.md`）
- [x] 收尾：`projects/02-shell/README.md`、tag `p2-done`
- [ ] 待补：三档尺寸人工截图对比、push 到远端

## 做了什么

- 项目路径：`projects/02-shell/`
- 关键文件：

| 文件 | 职责 |
|---|---|
| `CMakeLists.txt` / `main.cpp` | 工程配置（`OUTPUT_DIRECTORY` 错开同名目录、`QT_QML_SINGLETON_TYPE` 注册单例）、Basic 风格、`loadFromModule("DashboardShell", "Main")` |
| `qml/UiConst.qml` | `pragma Singleton` 常量：间距/圆角/字号/颜色/布局尺寸，颜色按 Surface / Text / Border / Accent / Status 分组 |
| `qml/Main.qml` | `ApplicationWindow`：header 状态栏、footer 页脚、宽屏侧栏 / 窄屏 Drawer、StackView、Toast（带级别）、Shortcut（Ctrl+1~4、F1）、帮助 Dialog |
| `qml/NavList.qml` | 导航列表（侧栏与抽屉共用）：`signal activated`、`currentIndex`、↑/↓ 键盘导航、深色侧栏文字与高亮配色 |
| `qml/StatusLed.qml` | 连接指示灯：在线时呼吸闪烁，停止时 `onStopped` 复位 opacity |
| `qml/OverviewPage.qml` | 概览：内联 `StatCard` + `GridLayout` 自适应列数、`Screen` 信息、`TextMetrics` 宽度/省略演示 |
| `qml/DevicesPage.qml` | 设备列表：`ListModel` + 搜索框（Enter 过滤 / Esc 清空，`Keys`）、`StatusLed`、行显隐过滤 |
| `qml/LogsPage.qml` | 日志：`ListView`、清空按钮 + `signal logsCleared()`、窄宽度两行布局 |
| `qml/SettingsPage.qml` | 设置占位：`ComboBox` / `CheckBox` |

### 页面与功能要点

| 页面/区域 | 验证点 |
|---|---|
| 外壳（Main） | 1280×800 显示固定侧栏；< 900 变紧凑模式（☰ 打开 Drawer）；header 高 48、footer 高 28 |
| OverviewPage | 卡片 GridLayout 随宽度 3→2→1 列；`Content area size` / `Screen` / `TextMetrics` 数值实时更新 |
| DevicesPage | 搜索框 Enter 过滤、Esc 清空；行用 `visible: matched` 隐藏；`Showing all devices, total: 3` ↔ `Filter text [controller], 1 matched` |
| LogsPage | 清空后 0 条、按钮变灰、显示「Logs have been cleared」并发出 `logsCleared` 信号；页面宽 < 780 时消息换到第二行 |
| SettingsPage | ComboBox 切换 Operator / Engineer 后下方标签同步更新 |
| 状态栏 | StatusLed 在线呼吸、离线复位；Switch 切换 `deviceOnline`（状态文字/LED 颜色联动）；时钟每秒刷新 |
| Toast | `show(text, level)` 按 INFO/WARN/ERROR 换背景色；2.5 秒后自动淡出；重复触发重新计时 |
| 快捷键/焦点 | Ctrl+1..4 切页；F1 打开帮助、Esc 关闭；侧栏/抽屉 NavList 支持 ↑/↓ 循环切换 |

### 5 个扩展练习结果

1. **在线/离线切换**：header 增加 `Switch`。实测初始 `deviceOnline=true / checked=true`；点击一次 `deviceOnline=false / checked=false`、文字变 Connect、LED 变离线色 `#9ca3af`；再点一次恢复。
2. **Toast 级别 + 页面信号**：`toast.show(text, level)` 按级别绑定背景色（INFO `#2563eb` / WARN `#d97706` / ERROR `#ee4567`），文本带 `[LEVEL]` 前缀；`LogsPage.logsCleared` 信号在 Main 的 `Component` 里连接，清空日志弹出 toast。
3. **LogsPage 两行布局**：`page.compact: width < UiConst.logTableBreakpoint`（780）。实测：窗口 1280→页宽 1080（单行）、1000→800（单行）、900→700（两行）、800→800（单行）、760→760（两行）、720→720（两行）。
4. **NavList 键盘导航**：`Keys.onUpPressed / onDownPressed` 通过 `activated(index)` 走 Main 的 `goToPage`，不在 NavList 内改 `currentIndex`（保持绑定）；实测宽屏 Down 0→1→2→3→0、Up 3→0；窄屏打开 Drawer 后同样可用；侧栏/抽屉的 `Navigation` 标题与文字配色已适配深色背景。
5. **UiConst 主题分组**：颜色分为 Surface / Text / Border / Accent / Status 五组，`colorMuted` 归 Text、`colorSidebarActive` 归 Surface；NavList 的选中/未选中文字与背景开始使用 `colorSidebarText` / `colorToastText` / `colorSidebarActive`。

## 三个新认知

1. **`width`、`implicitWidth`、`Layout.preferredWidth` 是三种不同角色的尺寸。**
   `width/height` 是最终几何；`implicitWidth/Height` 是控件自己算出的「自然尺寸」（如 Button 按文字算）；`Layout.preferredWidth` 是 Layout 子项给父布局的「首选尺寸」。Layout 分配空间时先看 `Layout.minimum/maximum` 约束，再看 `preferred`，没设就用 `implicit`，按 `fillWidth` 分剩余空间，最后写入子项 `width`——所以 **Layout 子项上直接写 `width` 会被覆盖**。同理，Layout 子项不能写 `anchors`（会告警 `Detected anchors on an item that is managed by a layout`），只有父级是普通 `Item` 时才用 anchors。
2. **断点要用「实际可用宽度」设计，并验证它可以被触发。**
   `compact: width < breakpoint` 绑定窗口宽度即可自适应；但页面内的二级断点要基于页面实际宽度算可达性——本工程窗口最小 720、宽屏有 200px 侧栏，页面宽度最小是 700（900 宽窗口时），最初 `logTableBreakpoint=520` 永远不成立；改成 780 后才会在 720~779 / 900~959 窗口出现两行。同时侧栏开关会让页宽在 900 附近跳变（900 宽页宽 700 反而比 800 宽页宽 800 更窄），断点设计要接受这种非单调。
3. **键盘交互要把「焦点」当成一等公民，控件状态要靠绑定同步。**
   `Shortcut` 是窗口级、不依赖焦点；`Keys` 只在元素持有 `activeFocus` 时触发（未接受的键会向上冒泡到父项的 `Keys`）。`Keys.onPressed` 里的 `event` 是 `QKeyEvent`（`event.key === Qt.Key_Up`），不是 `Keys.upPressed` 信号；`entries` 是 JS 数组用 `.length` 不是 `.count()`；`event.accepted = true` 只能写在确实处理的按键分支里，否则会吞掉 Tab。交互控件内部会命令式写自己的属性（如 `Switch.checked`），所以状态同步要用 `checked: root.deviceOnline` + `onToggled: root.deviceOnline = checked`，不能两个信号重复处理，也不能只靠点击碰巧同步。另外 `ItemDelegate` 等 Control 没有 `color`，文字在 `contentItem` 里画（Basic 默认读 `palette`），改配色要么覆盖 `contentItem`/`background`，要么改 `palette`。

## 踩坑记录

| 现象 | 原因 | 解决 | 最小复现 |
|---|---|---|---|
| 1280 启动就进紧凑模式、侧栏消失 | 检查点 5 临时把 `compactBreakpoint` 改成 1400 忘改回 | 改回 `900` | `width < UiConst.compactBreakpoint` |
| StackView 切页时旧页闪一下 | `pushExit / popExit / replaceExit` 的动画写成了 `from: 0 → to: 1` | Exit 改为 `from: 1.0 → to: 0.0` | 切换页面观察透明度 |
| StatusLed 关闭 online 后圆点停在半透明（实测 0.66） | `SequentialAnimation on opacity` 停止时不会复位 opacity | 加 `onStopped: led.opacity = 1.0`（实测复位到 1.00，重新打开动画可恢复） | 动画中途把 `online` 设 false |
| LogsPage 两行布局永远不生效 | 断点 520 小于页面最小宽度 700 | `logTableBreakpoint: 780` | 窗口 720/900 时打印 `page.width` / `page.compact` |
| 侧栏 ↑/↓ 无反应 | `event === Keys.upPressed` 恒 false；`entries.count()` 不存在；`event.accepted` 无条件为 true | 用 `Keys.onUpPressed/onDownPressed`；`entries.length`；只对处理键 accept | NavList `Keys` 处理器 |
| NavList 只发信号不直接改高亮索引 | `currentIndex` 是从 `root.currentPage` 绑定下来的 | 只发 `activated(index)`，由 Main 改 `currentPage` 再流回绑定 | 在 NavList 里 `currentIndex = ...` 会断绑 |
| Switch 初始状态不一致 / 第一次点击无效 | 删了 `onClicked` 却漏 `checked: root.deviceOnline`；同时存在 `onToggled` + `onClicked` 时是靠顺序碰巧正确 | `checked: root.deviceOnline` + `onToggled: root.deviceOnline = checked`，去掉 `onClicked` | 鼠标点 Switc h 连续两次看 `deviceOnline/checked/text` |
| 深色侧栏上导航文字几乎看不见 | `ItemDelegate` 无 `color`，Basic 默认文字 `#090909`，背景改成 `#1f2937` | 自定义 `contentItem`（`colorSidebarText` / 选中 `colorToastText`）+ `background`（选中 `colorSidebarActive`）；"Navigation" 标题从 `colorMuted` 改 `colorSidebarText` | 侧栏 `color: UiConst.colorSidebar` |
| Toast 文字在 INFO 蓝底上看不清 | 统一用 `colorText` 深字，INFO 蓝底对比度约 2.84:1（低于 WCAG AA 4.5） | 待优化：按级别选文字色，或加深底色后统一白字 | `#2563eb` 底 + `#1f2937` 字 |
| `import QtQuick.Controls` 与其他文件不一致 | 其他文件用 `.Basic`，全局设了 Basic 所以表现一致 | 统一 `QtQuick.Controls.Basic` | 任取一个文件看 import |
| 英文文案不地道（直译/搭配/主谓一致） | 逐字翻译、缺搭配积累 | 修正并记录到 `~/English-learning/英文提升方案.md` | 见该文档第 2 节错句表 |

## 自测

- **`width` / `implicitWidth` / `Layout.preferredWidth`**：`width` 最终值；`implicitWidth` 控件自然尺寸（无外部约束时的默认）；`Layout.preferredWidth` 给 Layout 的首选值。Layout 分配优先级：`minimum/maximum` 约束 → `Layout.preferredWidth`（未设则用 `implicitWidth`）→ 按 `fillWidth` 分剩余 → 写入子项 `width`。
- **anchors 与 Layout 边界**：普通 `Item` 容器用 anchors（`left/right/top/bottom`、`fill`、`centerIn`、`margins`；同一轴不能又 anchors 又写 `width`）；Layout 子项只用 `Layout.fillWidth/fillHeight/preferredWidth/alignment`，写 anchors 会报 `Detected anchors on an item that is managed by a layout`。
- **Shortcut 与 Keys**：`Shortcut` 窗口级、不看焦点；`Keys` 依赖 `activeFocus`，未接受的键向上冒泡；`FocusScope` 是焦点作用域边界；调试看 `Window.activeFocusItem`。
- **高 DPI**：Qt 6 默认开启，QML 里都是逻辑像素，`Screen.devicePixelRatio` 只用于显示/调试，不要手动乘系数。
- **qmllint 结果**：`cmake --build --preset linux --target DashboardShell_qmllint` 零警告。

## 性能/质量数据

- 干净构建：5.50 s（Ninja + gcc 15.2，RelWithDebInfo）
- 产物：`build/02-shell/DashboardShell` 约 13 MB（RelWithDebInfo，含调试符号）
- 代码量：8 个 QML 文件 + `main.cpp` 共 1102 行
- 静态检查：`DashboardShell_qmllint` 零警告
- 运行时：`QT_QPA_PLATFORM=offscreen` 启动无 QML 警告；切页后 `StackView.depth == 1`
- 布局实测：窗口 1280→页宽 1080（单行日志/侧栏显示）；窗口 900→页宽 700（两行日志）；窗口 800→页宽 800（紧凑/单行）；窗口 720→页宽 720（两行日志/紧凑）
- 帧率 / 内存占用：未在真实显示环境测（无 GUI 会话下不做结论）

## 下周要补的债

- Toast 对比度：INFO/ERROR 文字颜色按级别调整或加深底色（当前 INFO 2.84:1、ERROR 3.97:1）；
- `NavList`：`entries.length === 0` 的除零保护；点击 header 控件后焦点离开 NavList 属正常行为，可在 README 说明「点侧栏或 Tab 回来」；
- `projects/02-shell/README.md` 已补；`p2-done` tag 已打；本地提交尚未 push；
- 三档窗口尺寸（1280×800 / 1024×640 / 800×480）的截图对比待人工确认；
- 英语输出继续按 `~/English-learning/英文提升方案.md` 执行（commit message / UI 文案全英文）；
- 第 3 周 P3：组件库与主题（`Theme.qml` 单例、控件 `background/contentItem` 定制、图标与资源、组件文档）。
