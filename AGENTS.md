# 项目记忆（AGENTS.md）

## 这是什么项目

- 个人 QML 学习项目：从 Qt Widgets 转向「**QML 前端 + C++ 业务**」，目标场景是嵌入式设备上位机（串口 / USB / TCP / UDP / Modbus）。
- 核心产物是 `QML学习方案.md`：16 周、4 阶段、P1~P14 项目的学习计划，包含架构蓝图、验收标准、资源链接。
- 后续会按方案在 `projects/` 下创建练习工程，最终做综合项目 `DeviceConsole`，并部署到 **RK3588** 开发板。
- 目标硬件：**RD-RK3588**（确认于 2026-12-08）。对应 `BoardConfig-rd-rk3588-*.mk` / `BoardConfig-multi-dtb-rd-rk3588-*.mk`，DTS 为 `kernel/arch/arm64/boot/dts/rockchip/rd-rk3588.dts`；厂商资料 `reference/RK3588-Linux使用指导文档.pdf`。第 14~16 周为 bring-up、上板部署、产品化验收。屏幕型号/分辨率待确认。

## 工作方式（重要，必须遵守）

- **不要直接替用户创建工程代码**。每个项目由 AI 编写「实现指导文档」，用户按文档一步步实现并学习；AI 只做讲解、答疑、代码审查和验收。
- 指导文档命名规则：`<序号>-<英文短名>实现指导.html`，放在对应项目目录下，例如 `projects/01-bindings/01-binding实现指导.html`。
- 指导文档必须包含：目标与前置检查、按步骤的实现顺序（每步可运行）、逐段知识点解释、检查点、常见坑与排错、验收清单、扩展练习、知识点索引。参考代码放进折叠块（`<details>`），鼓励用户先自己写。
- 每个项目目录里只放「指导文档 + 用户自己的代码」；AI 不预先生成 CMakeLists/main.cpp/QML 等工程文件。

## 当前进度

| 周 | 项目 | 目录 | 状态 |
|---|---|---|---|
| 1 | P1 绑定实验台 | `projects/01-bindings/` | ✅ 第 1 周完成（tag `p1-done`）：5 页 + 4 个改造题全部复验通过，`qmllint` 零警告；复盘笔记 `docs/notes/week-01.md`、周知识点/面试问答 `docs/interview/week-01.md`。遗留：温度页输入未夹紧/华氏开尔文未 trim（README 已知问题）；下一步第 2 周 P2 响应式设备仪表盘外壳 |
| 2 | P2 响应式设备仪表盘外壳 | `projects/02-shell/` | ✅ 第 2 周完成（tag `p2-done`）：第 1~10 步 + 5 个扩展练习完成并复验（`qmllint` 零警告、多尺寸布局/快捷键/Toast/Switch/键盘导航实测通过）；README `projects/02-shell/README.md`、复盘笔记 `docs/notes/week-02.md`、周知识点/面试问答 `docs/interview/week-02.md`。遗留：Toast INFO/ERROR 对比度、NavList 空列表保护、三档截图人工确认、未 push；下一步第 3 周 P3 组件库与主题 |
| 3 | P3 组件库与主题 | `projects/03-components/` | ✅ 第 3 周完成（tag `p3-done`）：Theme 单例 + 8 个组件 + GalleryPage 完成并复验（`qmllint` 零警告；主题切换、Toast、ConfirmDialog、ButtonGroup、LabeledField、SVG 实测通过；Theme+StatusLed+Toast 复制到新工程构建/检查/运行通过）。README `projects/03-components/README.md`、复盘笔记 `docs/notes/week-03.md`、知识点/面试问答 `docs/interview/week-03.md`。遗留：扩展练习（可选）未做、主题切换无过渡动画、ConfirmDialog 复制需带 AppButton、未 push；下一步第 4 周 P4 设备列表 |
| 4 | P4 设备列表（纯 QML 假数据） | `projects/04-devicelist/` | 未开始；实现指导已就绪：`projects/04-devicelist/04-devicelist实现指导.html` |
| 14~16 | P14 RK3588 上板 | `projects/14-rk3588/` | 未开始 |

- 指导文档里的命令已用 Qt 6.12.1 实测（构建通过、`qmllint` 零警告、运行无 QML 警告），文档中的代码可按步骤照写。
- `cmake` 不在 Windows PATH；**命令行**用 `D:/Qt/Tools/CMake_64/bin/cmake.exe`，**VS Code 内**用 CMakePresets（Qt 扩展会把 CMake 路径写进用户设置）；运行时需把 `D:/Qt/6.12.1/llvm-mingw_64/bin` 加入 PATH（否则缺 `libunwind.dll` 等）。
- 静态检查目标：`cmake --build --preset windows --target BindingsLab_qmllint`（等价于旧的 `cmake --build build/01-bindings --target BindingsLab_qmllint`；要求零警告）。
- VS Code 配置已跨平台并入 git：`.vscode/` 跟踪、`.vscode/` 不再进 `.gitignore`，`CMakeUserPresets.json` 保持忽略。

## 当前环境（2026-12-08 起，务必以此为准）

| 项 | 值 |
|---|---|
| Qt | **Qt 6.12.1**，安装根目录 `D:/Qt` |
| 主用 kit | `D:/Qt/6.12.1/llvm-mingw_64`（64-bit） |
| 编译器 | `D:/Qt/Tools/llvm-mingw2217_64/bin/clang++.exe` |
| 其他 kit | `D:/Qt/6.12.1/mingw_64`、`D:/Qt/6.12.1/msvc2022_64` |
| Qt Creator | 21.0.0，`D:/Qt/Tools/QtCreator` |
| Qt Design Studio | 4.1.1 LTS，`D:/Qt/Tools/QtDesignStudio-4.1.1-lts` |
| Qt Installer Framework | `D:/Qt/Tools/QtInstallerFramework` |
| 官方示例 | `D:/Qt/Examples/Qt-6.12.1` |
| 构建工具 | CMake（`D:/Qt/Tools/CMake_64`，3.30.5）、Ninja（`D:/Qt/Tools/Ninja`） |
| 第二平台 | **Ubuntu 26.04**：gcc + gdb + ninja + CMake ≥ 3.25；Qt 6.12.1 在 `/opt/Qt/6.12.1/gcc_64`（无 `~/Qt`），或用 apt 的 Qt6（≥ 6.8） |

- 构建配置以 `projects/<项目>/CMakePresets.json` 为准：`windows` / `linux` 两个 preset，用 `condition`（`${hostSystemName}`）自动只启用本机那个；`binaryDir` 为 `build/${sourceDirName}`，复制到新项目不用改。
- 旧版本 **Qt 6.9.2 已不再使用**；文档、命令、示例路径统一写 6.12.1，不要回退。
- 已安装模块：Quick、QuickControls2、SerialPort、SerialBus（Modbus/CAN）、Charts、Graphs、VirtualKeyboard、Sql、Network、QuickTest 等。
- Qt 6.12.1 下已用 `qt_add_qml_module` + `loadFromModule` 骨架实际编译通过。

## 技术约定

- 构建：CMake + Ninja + `qt_add_qml_module`，C++20；跨平台参数集中在项目根的 `CMakePresets.json`（`CMAKE_BUILD_TYPE=RelWithDebInfo`、`CMAKE_EXPORT_COMPILE_COMMANDS=ON`），`.vscode` 里不写 Qt/编译器绝对路径。
- VS Code：`cmake.useCMakePresets: "always"`，`cmake.sourceDirectory` 指向当前项目；任务用 CMake Tools 的 `type: "cmake"`；launch 用 `windows` / `linux` 平台块（LLDB / GDB）。
- UI：Qt Quick + Qt Quick Controls，使用 Basic 风格做自定义，不直接用 Material/Universal 默认皮肤。
- 分层：`QML View → ViewModel(QObject) → Domain/Service → ITransport`。
- **QML 只做展示与交互**；协议解析、线程、数据库、状态机、CRC、重连策略全部放 C++。
- 模型优先 `QAbstractListModel` + `QSortFilterProxyModel`；不用 `setContextProperty` 堆全局对象。
- 练习项目放 `projects/0X-xxx/`，每个项目独立可运行；综合项目为 `DeviceConsole`。
- 学习项目也要求：CMake 可构建、有 README、有验收记录。
- 板端：与桌面端共用同一套 QML/C++ 代码，只换平台插件（`eglfs` / `wayland`）和部署方式；Qt 交叉编译产物统一装到 sysroot 的 `/opt/qt6`，板端应用装到 `/opt/deviceconsole`，用 systemd 管理。

## 文档约定

- `QML学习方案.md` 是主文档。更新时保持「16 周 / 4 阶段 / 项目编号 P1~P14」的结构；版本与路径必须与上述环境一致。
- `QML学习方案.html` 是 md 的渲染版（手机/平板阅读用），**不要手改**：改完 md 后运行 `python docs/_build/build-plan-html.py` 重新生成（模板 `docs/_build/plan-template.html`，依赖 pandoc）。
- 新增项目或调整计划时，同步更新总览表、对应周次详情、资源链接。
- 每周结束两份笔记：`docs/notes/week-XX.md`（复盘）与 `docs/interview/week-XX.md`（本周知识点 + 面试高频问答，结构见 `docs/interview/README.md`）。
- 文档中的命令默认按 Windows + Git Bash 书写；板端（RK3588）命令按 Linux/Git Bash 书写并标注执行位置。

## 已知问题 / 经验

- Qt 在线安装器国内镜像 404（如 `tools_maintenance/...4.11.1...sha1`）通常是镜像同步滞后，不是 URL 错误。腾讯云 `https://mirrors.cloud.tencent.com/qt/`、上海交大 `https://mirror.sjtu.edu.cn/qt/` 同步较及时；阿里云/清华可能落后一个维护工具版本。
- Qt 在线安装器是并行安装，不会覆盖旧版本；装完在 Qt Creator 的 Kit 里切换。
- RK3588 厂商 SDK 通常自带旧版 Qt（Qt 5.x / 6.4~6.5）。要么按方案自己交叉编译 6.12.1，要么明确「板端就用厂商 Qt」，**不要两套 Qt 混用**；且板端 Qt 依赖的 glibc 必须与 rootfs 匹配，Ubuntu 18.04 的 glibc 2.27 往往不够新。
- RK3588 的 Mali-G610 走厂商 `libmali`；部分版本只支持 Wayland，EGLFS 报 `EGL not available` 时先确认驱动能力，而不是改 Qt 代码。
- 用户使用中文交流，回答用中文；代码注释可用中文。
- **官方 Qt 6.12.1 安装包不含 Debug 版 Qt 库**（`bin/Qt6Cored.dll` 不存在）。因此构建类型用 `RelWithDebInfo`，写 `Debug` 能编译但一运行就报找不到 `Qt6Cored.dll`。
- llvm-mingw 工具链**没有 gdb**，只有 LLDB：`D:/Qt/Tools/llvm-mingw2217_64/bin/lldb-mi.exe`、`lldb.exe`、`clangd.exe`。VS Code 的 `cppdbg` 要写 `MIMode: "lldb"`。
- Qt 6.12.1 自带 QML 语言服务器 `D:/Qt/6.12.1/llvm-mingw_64/bin/qmlls.exe`，可给 QML 补全/实时警告；但 `qmllint` 在 Windows 上**抓不到模块名大小写错误**（文件系统不敏感），只能靠实际运行发现。
- **`qt_add_qml_module` 的 URI 与可执行目标同名会在 Linux 上链接失败**：模块文件默认输出到 `<build>/<URI>/`，与同名的 ELF 可执行文件撞车，报 `ld: cannot open output file BindingsLab: Is a directory`。Windows 因 `.exe` 后缀不暴露。统一写法是加 `OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/<Target>_qml`。
- **VS Code 的 Qt QML 扩展会下载自带 qmlls（standalone 0.6/0.7）**，它能补全但解析不了 Qt 6.12 的 `*.qmltypes`，表现为每个 `import` 都报 `Warning: Warnings occurred while importing base modules: [import]`。必须在**用户设置**里加 `qt-qml.qmlls.customExePath` 指向 Qt 自带的 qmlls（Linux `/opt/Qt/6.12.1/gcc_64/bin/qmlls`，Windows `D:/Qt/6.12.1/llvm-mingw_64/bin/qmlls.exe`）；同一文件命令行跑 Qt 自带 qmlls 是 0 条诊断。
- 开发环境配置文档：`docs/vscode-setup.html`（Windows + Ubuntu 双平台：扩展、presets、settings/tasks/launch、qmlls、排错表）。
- VS Code 的 `settings.json` **没有按操作系统分支的语法**：构建相关路径必须进 `CMakePresets.json`（`condition` 需要 preset version 3+，本项目用 version 6 → CMake ≥ 3.25）；能按平台写的只有 `terminal.integrated.env.windows/.linux` 这类键，以及 launch 配置里的 `windows` / `linux` 块。
- CMake Tools 在 presets 模式下从 `cmake.sourceDirectory` 读 `CMakePresets.json`，所以 presets 必须放在项目目录（仓库根没有 CMakeLists.txt）。
- `cmake.cmakePath` 不进仓库：Qt 扩展检测到默认值 `cmake` 时会把 Qt 自带 CMake 写进用户设置，每台机器各用各的路径。
- Ubuntu 用 Qt 在线安装版时运行需要 `LD_LIBRARY_PATH`（launch 的 `linux` 块已设）；缺 xcb 插件依赖会报 `Could not load the Qt platform plugin "xcb"`，装 `libxcb-cursor0 libxcb-xinerama0 libxkbcommon-x11-0`；调试器是 gdb（`MIMode: "gdb"`）。
- `qt-qml.qmlls.customArgs` 是**整体替换**默认参数，写了它会丢掉 `-b<buildDir>`；加 import 路径要用 `qt-qml.qmlls.additionalImportPaths`。
- GUI 程序（`WIN32_EXECUTABLE ON`）在命令行里看不到 QML 报错，需 `QT_ASSUME_STDERR_HAS_CONSOLE=1`；QML 加载失败时 `engine.rootObjects().isEmpty()` 会静默退出，表现为「双击没反应」。
- QML 资源编译进 exe，改 QML 后必须重新构建；`windeployqt` 部署目录（`build/<项目>/dist`）只需在 DLL/模块变化时重跑。
