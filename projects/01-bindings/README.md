# P1 · 绑定实验台（BindingsLab）

Week 1 的练习工程：一个窗口、5 个演示页，全部围绕 QML 属性绑定。

目标是把三件事变成肌肉记忆：

- **单一数据源 + 派生**：只维护一个真实状态，其余 UI 全部由绑定算出来，不写 `onXxxChanged` 手工同步；
- **赋值会杀死绑定**：任何命令式写入（含 `Component.onCompleted` 里的初始化）都会让原绑定永久失效；
- **可撤销的绑定**：`Binding { when; restoreMode }` 能随时接管/归还，`Qt.binding()` 能在运行时重建。

## 目录

```
01-bindings/
├── 01-binding实现指导.html   # 分步实现指导（学习主线，先按它做）
├── 02-binding自测解析.html   # 三道绑定机制自测题 + 解析（写完第 9 步后看）
├── CMakeLists.txt
├── CMakePresets.json        # windows / linux 两个 preset，按 hostSystemName 自动启用
├── main.cpp                 # Basic 风格 + loadFromModule("BindingsLab", "Main")
└── qml/
    ├── Main.qml             # ApplicationWindow + TabBar + StackLayout
    ├── Section.qml          # 小节容器（标题 + 分割线 + 默认属性转 body.data）
    ├── ConverterPage.qml    # 第 6 步：温度换算，单一数据源 + 只读派生
    ├── LinkagePage.qml      # 第 7 步：一个滑块驱动四处视觉
    ├── CounterPage.qml      # 第 8 步：计数器 + ListModel 历史 + 撤销
    ├── BindingBreakPage.qml # 第 9 步：绑定破坏 与 Binding 元素开关
    └── LifecyclePage.qml    # 第 10 步：生命周期（Loader + Component 创建/销毁日志）
```

文档说明：每个项目目录只放「指导文档 + 自己的代码」，工程文件不预先生成。

## 构建与运行

在 `projects/01-bindings/` 目录下执行，产物落在仓库根的 `build/01-bindings/`。

### Linux（gcc + Qt 6.12.1）

```bash
cd projects/01-bindings
cmake --preset linux
cmake --build --preset linux

# 静态检查（要求零警告）
cmake --build --preset linux --target BindingsLab_qmllint

# 运行（Qt 在线安装版需要 LD_LIBRARY_PATH）
LD_LIBRARY_PATH=/opt/Qt/6.12.1/gcc_64/lib ../../build/01-bindings/BindingsLab
```

### Windows（llvm-mingw + Qt 6.12.1，Git Bash）

```bash
cd projects/01-bindings
D:/Qt/Tools/CMake_64/bin/cmake.exe --preset windows
D:/Qt/Tools/CMake_64/bin/cmake.exe --build --preset windows
D:/Qt/Tools/CMake_64/bin/cmake.exe --build --preset windows --target BindingsLab_qmllint

# 运行：需要 Qt 的 bin 在 PATH 里；GUI 程序看不到 QML 报错，加 QT_ASSUME_STDERR_HAS_CONSOLE=1
PATH="/d/Qt/6.12.1/llvm-mingw_64/bin:$PATH" \
QT_ASSUME_STDERR_HAS_CONSOLE=1 \
../../build/01-bindings/BindingsLab.exe
```

> 注意：官方 Qt 6.12.1 安装包不含 Debug 库，构建类型固定 `RelWithDebInfo`（已写在 preset 的 base 里）。写 `Debug` 能编译但启动时报找不到 `Qt6Cored.dll`。
>
> `qt_add_qml_module` 已加 `OUTPUT_DIRECTORY .../BindingsLab_qml`，避免 Linux 下 QML 模块目录与同名可执行文件冲突。

## 进度与验收记录

| 页面 | 对应步骤 | 检查点 | 状态 |
|---|---|---|---|
| 骨架（目录 / CMakeLists / main.cpp） | 第 1~3 步 | 检查点 1、2 | ✅ 通过 |
| Main.qml 壳 | 第 4 步 | 检查点 3 | ✅ 通过 |
| Section.qml | 第 5 步 | 检查点 4 | ✅ 通过 |
| ConverterPage.qml | 第 6 步 | 检查点 5 | ✅ 通过 |
| LinkagePage.qml | 第 7 步 | 检查点 6 | ✅ 通过 |
| CounterPage.qml | 第 8 步 | 检查点 7 | ✅ 通过 |
| BindingBreakPage.qml | 第 9 步 | 检查点 8 | ✅ 通过 |
| LifecyclePage.qml | 第 10 步 | 检查点 9 | ✅ 通过 |

第 12 步验收记录（2026-12-16 检查）：

| 项 | 状态 | 备注 |
|---|---|---|
| 12.1 验收自查清单 | 🟡 待确认 | 代码侧三条已满足：`qmllint` 零警告、5 页可操作、无 `onValueChanged` 手工同步；口头/理解类三条需本人过一遍 |
| 12.2① 双向输入（温度页摄氏度输入框） | ✅ 完成 | 唯一数据源仍为 `celsius` |
| 12.2② 渐变联动（LinkagePage 色块换 Gradient） | ✅ 完成 | 两个色块均已改为 `Gradient`，stop 颜色/位置都绑定到 `slider.value`；alpha 已改回 `1.0`，首 stop 色相改为 `0.55 - 0.55*v`（不再出现负值被夹） |
| 12.2③ 计数器「重做」 | ✅ 完成 | `change()` 开头已 `undoHist.clear()`；「重置」`enabled` 已加 `|| undoHist.count > 0`；实测 +1,+1,撤销,+10,重做→仍为 11，全撤销后可重做回 11 |
| 12.2④ `Section.title` 改 `required property` | ✅ 完成 | 10 处调用都传了 `title`，`qmllint` 零警告；故意漏传时 `qmllint` 报 `Component is missing required property title from Section [required]`，运行期报 `Required property title was not initialized` |
| 12.3 复盘笔记 `docs/notes/week-01.md` | ❌ 未做 | 模板见 `QML学习方案.md` 9.2 |
| 12.4 打 tag `p1-done` | ❌ 未做 | `git tag` 目前为空 |

构建 / 静态检查记录（2026-12-13，Linux + Qt 6.12.1；第 10 步完成后复验；2026-12-16 第 12 步复验）：

- `cmake --build --preset linux`：通过；
- `--target BindingsLab_qmllint`：零警告（第 11 步的目标已达成）；
- `QT_QPA_PLATFORM=offscreen` 启动：无 QML 运行期警告（无 binding loop、无 undefined 属性）。

当前遗留的已知问题：

- 温度页的反向输入**没有夹紧到滑块范围**：`celsius` 输入超出 −40~100（或开尔文输入落到 −40 °C 以下）时，`Slider` 会把 `value` 夹到区间端点，而 `page.celsius` 不受限，导致「标签显示 200 °C、滑块停在 100」的不一致。修法：输入侧 `Math.max(-40, Math.min(100, v))`，或放宽 `Slider` 的 `from`/`to`。
- （已修，2026-12-16）计数器「重做」栈未清空、联动页渐变 alpha/色相越界，复验均通过。

## 检查点 8 的自测要点（绑定破坏页）

1. 拉「容器宽度」滑块，蓝块跟着变宽变窄；
2. 点「width = 120」，蓝块变 120；
3. 再拉滑块，**蓝块不动**——绑定已死；
4. 点「恢复绑定」，再拉滑块，蓝块又跟着动（这是重建，不是恢复旧绑定）；
5. 关掉橙色区「绑定生效」，橙块回到 200；打开，又跟随容器。

三题的机制解析（赋值 vs `Qt.binding()`、`restoreMode` 的存档/归还、何时该用哪种）见 `02-binding自测解析.html`。

## 检查点 9 的自测要点（生命周期页）

1. 启动后日志第一条是 `LifecyclePage 根对象 onCompleted`；
2. 点「创建子组件」，日志追加 `Loader 内子组件 onCompleted`，控制台同步打印；
3. 点「销毁子组件」，追加 `Loader 内子组件 onDestruction`，再点「清空日志」应回到空状态；
4. 结论（已实测）：同一组件内 `onCompleted` 是**父 → 子**，`onDestruction` 是**子 → 父**；而 Loader 创建的子组件是**独立组件**，它的完成/销毁与页面初始化顺序无关。
