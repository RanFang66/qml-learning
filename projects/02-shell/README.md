# P2 · 响应式设备仪表盘外壳（DashboardShell）

Week 2 的练习工程：一个设备上位机外壳——宽屏固定侧栏、窄屏 `Drawer`、顶部状态栏、`StackView` 页面内容区、自动消失的 Toast、全局快捷键。重点是布局与交互规则，不是页面业务。

学完这一周要能回答 / 做到：

- **三种尺寸的职责**：`width/height`（最终尺寸）、`implicitWidth/Height`（控件自然尺寸）、`Layout.preferredWidth`（给布局的首选尺寸）的区别与 Layout 分配优先级；
- **anchors 与 Layout 的边界**：普通 Item 容器用 `anchors`（`fill`、`centerIn`、`margins`），Layout 子项只能用 `Layout.*`；
- **响应式断点**：按窗口/内容宽度切换布局（侧栏 ↔ Drawer、日志单行 ↔ 两行），并验证断点的可达性；
- **Controls 外壳**：`ApplicationWindow` 的 `header/footer/contentItem`、`Drawer`、`ToolBar`、`StackView` 的 `push/pop/replaceCurrentItem` 与过渡；
- **键盘与焦点**：`Shortcut`（窗口级） vs `Keys`（依赖 `activeFocus`）、`FocusScope`、`ItemDelegate` 等 Control 的 `contentItem`/`background` 定制；
- **高 DPI 与文本度量**：Qt 6 默认高 DPI（逻辑像素）、`Screen`、`TextMetrics`、`FontLoader`；
- **统一常量与主题雏形**：QML 单例 `UiConst`（`pragma Singleton` + `QT_QML_SINGLETON_TYPE`），颜色按语义分组。

## 目录

```
02-shell/
├── 02-shell实现指导.html     # 分步实现指导（学习主线，先按它做）
├── CMakeLists.txt
├── CMakePresets.json         # windows / linux 两个 preset（从 01-bindings 复制）
├── main.cpp                  # Basic 风格 + loadFromModule("DashboardShell", "Main")
├── README.md
└── qml/
    ├── Main.qml              # ApplicationWindow：header 状态栏 / footer / 侧栏或 Drawer / StackView / Toast / Shortcut / 帮助 Dialog
    ├── UiConst.qml           # pragma Singleton：间距、圆角、字号、颜色（Surface/Text/Border/Accent/Status）、布局尺寸
    ├── StatusLed.qml         # 连接指示灯（在线呼吸闪烁，停止时复位 opacity）
    ├── NavList.qml           # 导航列表（侧栏与抽屉共用；↑/↓ 键盘导航；深色侧栏配色）
    ├── OverviewPage.qml      # 概览：StatCard 内联组件 + GridLayout 自适应列数 + Screen + TextMetrics
    ├── DevicesPage.qml       # 设备列表：ListModel + 搜索（Enter/Esc）+ StatusLed + 过滤
    ├── LogsPage.qml          # 日志：ListView + 清空（logsCleared 信号）+ 窄宽度两行布局
    └── SettingsPage.qml      # 设置占位：ComboBox / CheckBox
```

## 功能与操作

| 区域/功能 | 说明 |
|---|---|
| 响应式导航 | 窗口宽 ≥ 900 显示固定侧栏；< 900 进入紧凑模式，侧栏隐藏、header 出现 ☰ 按钮打开 `Drawer`；窗口拉宽时抽屉自动关闭 |
| 顶部状态栏 | ☰（仅紧凑模式）、当前页标题、连接状态灯 + Connected/Disconnected 文字、在线开关 Switch、每秒刷新的时钟、`Operator · Local` |
| StackView 内容区 | 4 个页面（Overview / Devices / Logs / Settings），切换带 160ms 淡入淡出，栈深度始终为 1 |
| 概览页 | 卡片 GridLayout 随宽度 3→2→1 列（断点 820 / 520）；显示内容区尺寸、屏幕尺寸、设备像素比、TextMetrics 测量与省略结果 |
| 设备页 | 搜索框：Enter 提交过滤、Esc 清空；行显隐由 `filterText` 派生；每行 StatusLed 显示在线状态 |
| 日志页 | 清空按钮（空列表时禁用）触发 `logsCleared` 信号，外壳弹 Toast；页面宽 < 780 时消息换到第二行显示 |
| 设置页 | User Mode 下拉框（Operator / Engineer）与下方文字联动；三个 CheckBox 占位 |
| 底部 Toast | `show(text, level)` 按级别（INFO / WARN / ERROR）切换背景色；2.5 秒后自动淡出，重复触发重新计时 |
| 底部页脚 | `Ready · 当前页 / 总页数`、`Content Area: 宽 x 高`（随窗口实时更新） |
| 快捷键 | `Ctrl+1` ~ `Ctrl+4` 切页；`F1` 打开快捷键帮助对话框，`Esc` 关闭 |
| 键盘导航 | 焦点在侧栏/抽屉 `NavList` 上时，`↑`/`↓` 循环切换页面（Home 端：0 按 ↑ 到最后一页） |

## 构建与运行

在 `projects/02-shell/` 目录下执行，产物落在仓库根的 `build/02-shell/`。

### Linux（gcc + Qt 6.12.1）

```bash
cd projects/02-shell
cmake --preset linux
cmake --build --preset linux

# 静态检查（要求零警告）
cmake --build --preset linux --target DashboardShell_qmllint

# 运行（构建产物已带 rpath；显式加 LD_LIBRARY_PATH 仅作兜底）
LD_LIBRARY_PATH=/opt/Qt/6.12.1/gcc_64/lib ../../build/02-shell/DashboardShell
```

### Windows（llvm-mingw + Qt 6.12.1，Git Bash）

```bash
cd projects/02-shell
D:/Qt/Tools/CMake_64/bin/cmake.exe --preset windows
D:/Qt/Tools/CMake_64/bin/cmake.exe --build --preset windows
D:/Qt/Tools/CMake_64/bin/cmake.exe --build --preset windows --target DashboardShell_qmllint

PATH="/d/Qt/6.12.1/llvm-mingw_64/bin:$PATH" \
QT_ASSUME_STDERR_HAS_CONSOLE=1 \
../../build/02-shell/DashboardShell.exe
```

> 注意：官方 Qt 6.12.1 安装包不含 Debug 库，构建类型固定 `RelWithDebInfo`（已写在 preset 的 base 里）。
>
> `qt_add_qml_module` 已加 `OUTPUT_DIRECTORY .../DashboardShell_qml`，避免 Linux 下 QML 模块目录与同名可执行文件冲突。
>
> `UiConst.qml` 声明为单例需要两处配合：文件首行 `pragma Singleton` + `CMakeLists.txt` 里的 `set_source_files_properties(qml/UiConst.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)`；改完 CMakeLists 要重新 configure。

## 进度与验收记录

| 内容 | 对应步骤 | 状态 |
|---|---|---|
| 骨架 / CMakePresets / CMakeLists / main.cpp | 第 1~2 步 | ✅ |
| `UiConst.qml` 单例与常量 token | 第 3 步 | ✅ |
| `ApplicationWindow` 三段式与页脚 | 第 4 步 | ✅ |
| anchors 规则 / 响应式断点（900） | 第 5 步 | ✅ |
| 侧栏 / Drawer / NavList | 第 6 步 | ✅ |
| StackView + 切换过渡（depth 恒为 1） | 第 7 步 | ✅ |
| Overview / Devices / Logs / Settings 四页 | 第 8 步 | ✅ |
| StatusLed + 状态栏 + 分级 Toast | 第 9 步 | ✅ |
| Shortcut / Keys / 焦点 / 帮助 Dialog | 第 10 步 | ✅ |
| 高 DPI / Screen / TextMetrics / FontLoader 认知 | 第 11 步 | ✅ |
| `DashboardShell_qmllint` 零警告 | 第 12 步 | ✅ |

第 2 周检查（2026-12-19 ~ 12-21，Linux + Qt 6.12.1）：

- 构建通过；`DashboardShell_qmllint` **零警告**；
- 离屏启动无 QML 警告；切页后 `StackView.depth == 1`；
- 真实按键事件验证：`Ctrl+2` → 第 2 页、`Ctrl+4` → 第 4 页、`F1` 打开帮助、`Esc` 关闭；
- 鼠标点击 Switch 验证：初始 `deviceOnline=true / checked=true`，点击后 `false / false`、文字 `Connect`、LED 变离线色 `#9ca3af`，再点恢复；
- 布局实测（`LogsPage` 宽度 / 紧凑状态）：窗口 1280→1080 单行；1000→800 单行；900→700 两行；800→800 紧凑单行；760→760 两行；720→720 两行；
- 键盘导航实测：宽屏 Down 0→1→2→3→0、Up 3→0；窄屏打开 Drawer 后同样可用；
- 清空日志：5 条→0 条、按钮变灰、显示「Logs have been cleared」、Toast 弹出并按 2.5s 自动消失；
- 显式截图对比（1280×800 / 1024×640 / 800×480）待人工确认。

### 5 个扩展练习

| 练习 | 做法 | 状态 |
|---|---|---|
| ① 在线/离线切换 | header 增加 Switch：`checked: root.deviceOnline` + `onToggled: root.deviceOnline = checked`，状态文字、LED、开关同步 | ✅ |
| ② Toast 级别 + 页面信号 | `show(text, level)` 按级别绑定背景色；`LogsPage.logsCleared` 信号由 Main 连接并弹 INFO toast | ✅ |
| ③ LogsPage 二级响应式 | `page.compact: width < UiConst.logTableBreakpoint`（780），消息在窄页换到第二行 | ✅ |
| ④ NavList 键盘导航 | `Keys.onUpPressed / onDownPressed` → `activated(index)`；不直接改 `currentIndex` 绑定；抽屉打开时 `onOpened` 里 `forceActiveFocus()` | ✅ |
| ⑤ UiConst 主题分组 | 颜色按 Surface / Text / Border / Accent / Status 分组；NavList 使用 `colorSidebarText` / `colorToastText` / `colorSidebarActive` | ✅ |

## 已知问题与遗留

- **Toast 文字对比度**：当前统一用 `colorText` 深色字；INFO 蓝底 `#2563eb` 对比度约 2.84:1（低于 WCAG AA 4.5:1），ERROR `#ee4567` 约 3.97:1。可改为按级别选择文字颜色，或加深底色后统一用 `colorToastText`。
- `NavList` 的 `entries.length === 0` 边界未加保护（当前固定 4 项，不影响）；`colorToastBg` 这个 token 目前未被使用（Toast 背景按级别着色）。
- 键盘导航依赖焦点在 `NavList` 上：点击 header 里的 Switch 等控件后焦点会移走，需要点击侧栏或 Tab/☰ 再把焦点交回（`Keys` 的正常行为）。
- 动画/时钟时长（`160` / `150` / `700` / `1000`）仍为字面量，未收进 `UiConst`（不属于尺寸/间距，可选）。
- 三档窗口尺寸的截图对比待人工补；`docs/notes/week-02.md`、`docs/interview/week-02.md` 已写。

## 质量记录（2026-12-19，Linux + Qt 6.12.1）

- 干净构建：5.50 s（Ninja + gcc 15.2，RelWithDebInfo）
- 产物：`build/02-shell/DashboardShell` 约 13 MB（RelWithDebInfo，含调试符号）
- 代码量：8 个 QML 文件 + `main.cpp` 共 1102 行
- 静态检查：`DashboardShell_qmllint` 零警告
- 运行：`QT_QPA_PLATFORM=offscreen` 启动无 QML 警告
- 帧率 / 内存：未在真实显示环境测

## 检查点自测要点

1. 拖窗口 1280→800：900 是分界，跨过时侧栏消失、☰ 出现；抽屉打开时拉宽窗口会自动关闭；
2. 点 ☰ 打开抽屉，用 ↑/↓ 切页；再点 ☰ 后抽屉关闭、页面切换；
3. 按 `Ctrl+2` 到设备页，在搜索框输入 `plc` 回车只剩一行，按 `Esc` 清空恢复全部；
4. 切到日志页点 Clear：列表清空、按钮变灰、Toast 显示 `[INFO] Logs have been cleared` 约 2.5 秒后淡出；
5. 把窗口缩到 720 宽再进日志页：时间/级别一行、消息换到下一行；
6. 按 `F1` 打开快捷键帮助，`Esc` 关闭；`Tab` 焦点在控件间移动；
7. 点一下 header 的 Switch：状态文字 Connected/Disconnected、LED 颜色和呼吸动画、开关自身三者同步。
