# 第 1 周：绑定实验台（P1）

- 项目：`projects/01-bindings/`
- 日期：2026-12-10 ~ 2026-12-16
- 配套：`docs/interview/week-01.md`（本周知识点与面试高频问答）、`projects/01-bindings/README.md`

## 本周目标

- [x] 完成 P1 绑定实验台 5 个演示页（第 6~10 步，检查点 5~9 通过）
- [x] `BindingsLab_qmllint` 零警告（第 11 步）
- [x] 完成第 12 步 4 个改造题（双向输入、渐变联动、计数器重做、`required property`）
- [x] 验收清单 12.1 自查
- [x] 写周复盘笔记 + 知识点/面试文档
- [x] 打 tag `p1-done`

## 做了什么

- 项目路径：`projects/01-bindings/`（Linux 从零构建通过，同时保留 Windows preset）
- 关键文件：
  - `qml/Main.qml`（ApplicationWindow + TabBar + StackLayout）
  - `qml/Section.qml`（`default property alias content: body.data` + `required property string title`）
  - `qml/ConverterPage.qml`（第 6 步）
  - `qml/LinkagePage.qml`（第 7 步）
  - `qml/CounterPage.qml`（第 8 步）
  - `qml/BindingBreakPage.qml`（第 9 步）
  - `qml/LifecyclePage.qml`（第 10 步）
  - `01-binding实现指导.html`、`02-binding自测解析.html`、`README.md`
- 环境/工程侧：修复 Linux 链接失败（QML 模块输出目录与可执行文件同名）、修正 VS Code 的 Qt qmlls 配置、记录踩坑到 `AGENTS.md` 与 `docs/vscode-setup.html`。

### 5 个页面分别验证了什么

| 页面 | 验证点 | 关键写法 |
|---|---|---|
| ConverterPage | 单一数据源 + 只读派生；反向输入只写 `celsius` | `readonly property fahrenheit: celsius * 9 / 5 + 32`；`onMoved: page.celsius = value` + `Binding { target: celsiusSlider; property: "value"; value: page.celsius; restoreMode: Binding.RestoreNone }` |
| LinkagePage | 一个滑块驱动四处视觉，零手工同步；改造题② 渐变 | `ProgressBar.value`、`Label.text`、两个 `Rectangle.gradient` 的 stop 颜色/位置都直接绑定 `slider.value` |
| CounterPage | ListModel 历史；改造题③ 撤销/重做双栈 | `history` + `undoHist` 两个 ListModel，`get/append/remove/clear`；`change()` 先 `undoHist.clear()` |
| BindingBreakPage | 赋值永久杀绑定；`Qt.binding()` 重建；`Binding { when }` 开关 + `restoreMode` | `width = 120` 后拖动容器不再跟；`rect.width = Qt.binding(function() { return ... })` 重建；橙色块用 `Binding { when: ... }` |
| LifecyclePage | `Component.onCompleted` / `onDestruction` 时机；Loader 动态创建/销毁 | `Loader { active; sourceComponent }`，日志 `ListModel` + `console.log` |

### 第 12 步 4 个改造题结果

1. **双向输入** ✅：温度页加摄氏度输入框，仍只有 `celsius` 一个可写源；
2. **渐变联动** ✅：两个色块换 `Gradient`，stop 颜色/位置绑定 `slider.value`（修掉过 alpha 0.1 与色相负值两处问题）；
3. **计数器重做** ✅：`undoHist` 第二栈，`change()` 清空 redo 栈，「重置」条件加上 `undoHist.count > 0`；
4. **`required`** ✅：`Section.title` 改 `required property string title`，10 处调用全部传值；故意漏传时 `qmllint` 报 `[required]`、运行期报 `Required property title was not initialized`。

## 三个新认知

1. **绑定是属性上的"槽位"，赋值会把它摘掉且不可自动恢复。**
   绑定不是监听器列表：`width: parent.width` 占着 `width` 的绑定槽，`width = 100`（包括写在 `Component.onCompleted` 里）会把槽清空写入常量；`parent.width` 再变也不会通知它。要恢复只能在命令式代码里重建：`width = Qt.binding(function() { return parent.width })`，或者一开始就别用赋值，改成 `manual ? 100 : parent.width` / `Binding { when: !manual }`。
2. **双向控件要拆成"回写 + Binding 推值"两半。**
   Slider 拖动时内部会给 `value` 赋值，所以直接写 `value: page.celsius` 一拖就断绑。正确做法：用户输入走 `onMoved: page.celsius = value` 写回唯一数据源；数据源变化走独立的 `Binding` 元素推给滑块，并配 `restoreMode: Binding.RestoreNone` 防止销毁时恢复过期值。`Binding` 的 `when` 控制开关，`restoreMode` 的四种值（None/Binding/Value/BindingOrValue，默认最后一个）决定停用后恢复什么。
3. **生命周期钩子能做的事比想象中少，`Bound` 让工具能静态检查。**
   官方文档写 `onCompleted`/`onDestruction` 的 handler 顺序 **undefined**（实测父先于子、销毁子先于父，但兄弟顺序不保证），所以不能靠它排初始化/清理顺序；`onCompleted` 只做纯 UI 初始化，C++ 数据应通过 `Q_PROPERTY + NOTIFY` 绑定或等就绪信号，而不是在钩子里读一次。`pragma ComponentBehavior: Bound` 把内层组件绑定到原上下文并取消 delegate 私有 context，模型字段必须 `required property` 声明，`qmllint` 才能保证正确代码零警告、拼错名准确报错。

## 踩坑记录

| 现象 | 原因 | 解决 | 最小复现 |
|---|---|---|---|
| Linux 链接失败：`ld: cannot open output file BindingsLab: Is a directory` | `qt_add_qml_module` 的 URI 与可执行目标同名，模块默认输出目录 `<build>/BindingsLab/` 与 ELF 可执行文件撞名（Windows 有 `.exe` 不暴露） | `qt_add_qml_module(... OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/BindingsLab_qml ...)` | `projects/01-bindings/CMakeLists.txt` |
| VS Code 每个 `import` 都报 `Warnings occurred while importing base modules: [import]` | Qt QML 扩展下载了自带的 standalone qmlls 0.6，解析不了 Qt 6.12 的 `*.qmltypes` | 用户设置加 `qt-qml.qmlls.customExePath` 指向 `/opt/Qt/6.12.1/gcc_64/bin/qmlls` | 用旧 qmlls 对同一文件 `-b build/01-bindings` 复现 15 条诊断；Qt 自带 qmlls 为 0 条 |
| 「清空」按钮盖住输入框左边 | `Button` 写成了 `TextField` 的子项，不是 `RowLayout` 的兄弟项（实测 TextField 504×40，Button 100×40 在 (0,0)） | 把 `Button` 移出 `TextField` 到 `RowLayout` 同级 | `ConverterPage.qml` 华氏/开尔文行 |
| 空输入按回车，温度变成 -17.78 °C | `Number("") === 0` 不是 `NaN`，只判 `isNaN` 拦不住 | 先 `text.trim()`，再判非空 + `isNaN`（目前只有摄氏度输入框补了） | `ConverterPage.qml` `onEditingFinished` |
| 计数器：+1,+1,撤销,+10 后点「重做」跳到 2 | 新操作没有清空 redo 栈；「重置」也没看 `undoHist` | `change()` 开头 `undoHist.clear()`；`enabled` 加 `|| undoHist.count > 0` | `CounterPage.qml` `change/redo/reset` |
| 进度条渐变几乎看不见 | 两个 stop 的 alpha 写成 `0.1`（应为 `1.0`） | 改回 `1.0` | `LinkagePage.qml` 内层 `Rectangle.gradient` |
| 滑块拉到 92%~100% 渐变变纯红 | 色相 `0.55 - v * 0.6` 为负，`Qt.hsla` 把负色相当 0 | 改成 `0.55 - v * 0.55` | `Qt.hsla(-0.05, ...)` 与 hue 0 同为 `#eb4747` |
| `qmllint` 报 `Could not find property "spread"` | `spread` 属于 `QtQuick.Shapes` 的 `ShapeGradient`，QtQuick 的 `Gradient` 只有 `orientation` + `stops` | `Rectangle` 里不用 `spread`；需要角度/铺张模式用 `QtQuick.Shapes` 的 `LinearGradient` | 任意 `Gradient { spread: ... }` |
| `Section` 漏传 `title` | 改成 `required property` 后必须赋值 | 补全 10 处调用；故意漏传验证：`qmllint` 报 `Component is missing required property title from Section [required]`，运行期报 `Required property title was not initialized` | 删掉任意一个 `Section` 的 `title` |

## 自测

- `width` 绑定被断开的代码（BindingBreakPage）：
  ```qml
  // 先绑着：width: container.width * 0.5
  width = 120   // 点击按钮后：绑定被移除，拖容器不再变化
  ```
- 用 `Qt.binding()` 重建绑定的代码：
  ```qml
  rect.width = Qt.binding(function() { return container.width * 0.5 })
  ```
- 用 `Binding` 元素做开关/恢复的代码（ConverterPage 滑块）：
  ```qml
  Binding {
      target: celsiusSlider
      property: "value"
      value: page.celsius
      restoreMode: Binding.RestoreNone
  }
  ```
- `qmllint` 结果：`BindingsLab_qmllint` 零警告（第 11 步达成，第 12 步改造后复验仍为零）。

## 性能/质量数据

- 干净构建：3.35 s（Ninja + gcc 15.2，RelWithDebInfo，36 个构建步骤）
- 产物：`build/01-bindings/BindingsLab` 约 7.9 MB（RelWithDebInfo 带调试符号）
- 启动到 `LifecyclePage 根对象 onCompleted`：offscreen 无头环境 5 次中位数 64 ms（仅作量级参考）
- 代码量：7 个 QML 文件 + `main.cpp` 共 909 行
- 静态检查：`cmake --build --preset linux --target BindingsLab_qmllint` 零警告
- 运行时：`QT_QPA_PLATFORM=offscreen` 启动无 QML 警告（无 binding loop、无 undefined 属性）
- 帧率 / 内存占用：未在真实显示环境测（无 GUI 会话下不做数据结论，留待后续项目用 qmlprofiler 补）

## 下周要补的债

- `ConverterPage.qml`：三个输入框统一 `trim` + 空串判断，并把换算结果夹紧到滑块范围 `-40 ~ 100`（当前华氏/开尔文输入仍未 trim，也未夹紧，README 已有记录）；
- 清理 `LinkagePage.qml` 里注释掉的旧 `color:` 行与行尾空格；
- `README.md` 的「构建与运行」命令仍默认 Linux 需 `LD_LIBRARY_PATH`，可补一句 rpath 已内嵌；
- 尚未 `git push`（本机比 `origin/main` 多提交，打 tag 后一起推）；
- 第 2 周进入阶段 A：P2 响应式设备仪表盘外壳（`anchors`、`Layouts`、`StackView`、`Shortcut`、高 DPI）。
