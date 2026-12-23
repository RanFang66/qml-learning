# QML 学习方案：从 Qt Widgets 到「QML 前端 + C++ 业务」

> 适用对象：熟悉 Qt C++ / Qt Widgets、做过多个上位机项目，准备转向 QML 并把 QML 用到嵌入式设备上位机中的开发者。
>
> 环境基线：Windows + **Qt 6.12.1 (llvm-mingw 64-bit)**，Qt Creator 21.0.0、Qt Design Studio 4.1.1 LTS、Qt Installer Framework；已具备 Charts、Graphs、SerialPort、SerialBus(Modbus/CAN)、VirtualKeyboard、Sql、Network、QuickTest 等模块。目标板为 **RK3588**（厂商 Linux SDK / Debian / Ubuntu，资料见 `reference/RK3588-Linux使用指导文档.pdf`）。
>
> 建议总周期：**16 周，每周 6~10 小时**（约 120~160 小时）。若每周只有 4 小时，按 1.5~2 倍周期顺延即可，阶段顺序不变。最后 5 周（第 12~16 周）为综合项目与 RK3588 上板实战，可按开发板 bring-up 情况弹性延长。
>
> 环境更新（2026-12-08）：本机已从 Qt 6.9.2 升级到 **Qt 6.12.1**，后续学习均以该版本为准；文中路径、示例目录与命令已同步。
>
> 手机阅读版：[`QML学习方案.html`](QML学习方案.html)（由本文件渲染，内容一致；改 md 后运行 `python docs/_build/build-plan-html.py` 重新生成）。

---

## 目录

- [0. 先读这一页（TL;DR）](#0-先读这一页tldr)
- [1. 目标、起点与环境](#1-目标起点与环境)
- [2. 思维转换：Widgets 开发者最容易踩的坑](#2-思维转换widgets-开发者最容易踩的坑)
- [3. 16 周路线总览](#3-16-周路线总览)
- [4. 分阶段详细计划](#4-分阶段详细计划)
- [5. 综合项目：DeviceConsole 架构蓝图](#5-综合项目deviceconsole-架构蓝图)
- [6. 嵌入式落地专题](#6-嵌入式落地专题)
- [7. 调试、性能与质量](#7-调试性能与质量)
- [8. 学习资源清单（文档 / 书 / 视频 / 社区）](#8-学习资源清单文档--书--视频--社区)
- [9. 每周执行模板与复盘方法](#9-每周执行模板与复盘方法)
- [10. 常见问题 FAQ](#10-常见问题-faq)
- [11. 通勤碎片时间学习（手机端）](#11-通勤碎片时间学习手机端)
- [附录 A. 术语表](#附录-a-术语表)
- [附录 B. 常用命令速查](#附录-b-常用命令速查)
- [附录 C. 阶段自测题](#附录-c-阶段自测题)

---

## 0. 先读这一页（TL;DR）

**路线一句话**：前 3 周只学「声明式 UI 思维」，第 4~11 周从 C++ 模型一路打通到串口/网络/曲线，第 12~13 周完成综合项目，第 14~16 周把它部署到 RK3588 上，做成一台能全屏运行、断电自恢复的设备监控终端。

**三条原则**

1. **每个知识点都必须落在一个能跑的程序里**——本方案共 13 个动手项目（P1~P13）+ 1 个 RK3588 部署实战（P14，分三周完成），每个都有验收标准。
2. **QML 只做展示与交互，协议、状态机、线程、存储全部在 C++**——从第 5 周开始强制自己遵守，避免学成「QML 里写业务」的坏习惯。
3. **以官方文档 + 本地示例为主，视频只用来破冰**——Qt 的 Examples 就在本机 `D:/Qt/Examples/Qt-6.12.1`，比大多数教程新且正确。

**今天就能做的三件事（约 1 小时）**

1. 打开 Qt Creator → Welcome → Examples，搜索 `coffee`，运行 `demos/coffee`，感受一下 QML 做出来的界面。
2. 用 Qt Creator 新建 `Qt Quick Application`（CMake，Qt 6.12），直接运行，然后改掉 `Main.qml` 里的文字再运行一次——先感受声明式 UI 的迭代方式（想边改边看，可以后面用 Qt Design Studio 的实时预览）。
3. 打开 [The Qt 6 Book](https://www.qt.io/product/qt6/qml-book)，读 Preface + 第 1 章「Meet Qt 6」。
4. 拿起开发板，翻到背面/丝印确认**板型型号**，拍照记下来；再翻 `reference/RK3588-Linux使用指导文档.pdf` 的「板型介绍」和「源码编译」，确认你需要哪份 `BoardConfig` 和屏幕 DTS。这一步 10 分钟，能省后面两周。

---

## 1. 目标、起点与环境

### 1.1 你的起点（已知）

- Qt C++、信号槽、QWidget/布局/Model-View、QSS、qmake/CMake 都熟。
- 有串口/USB/网络对接设备的工程经验，懂「粘包、心跳、重连、协议帧」这些真实问题。
- 缺的是：QML 语法与绑定机制、Qt Quick 的渲染/布局体系、C++ 与 QML 的边界设计、Qt Quick 在嵌入式上的部署与调优。

### 1.2 结业标准（能力清单）

学完后应能独立完成：

- [ ] 用 CMake + `qt_add_qml_module` 从零搭建 QML 工程，并解释 `main.cpp` 的启动流程。
- [ ] 熟练使用属性绑定、`property alias`、`required property`、状态与动画，写出**没有命令式赋值**的界面。
- [ ] 设计并实现可复用组件库与主题系统（深浅色、字号、间距统一管理）。
- [ ] 用 `QAbstractListModel` + `QSortFilterProxyModel` 驱动 `ListView/TableView`，支持 10 万级数据检索。
- [ ] 用 `Q_PROPERTY / Q_INVOKABLE / signal` 设计 ViewModel，做到 QML 零业务逻辑。
- [ ] 独立实现串口/ TCP / UDP 设备客户端：帧解析、心跳、重连、超时、日志、异常恢复。
- [ ] 用 Qt Graphs 或 Qt Charts 做 100 Hz 实时曲线而不掉帧。
- [ ] 用工作线程 + 环形缓冲承接 1 kHz 数据，UI 稳定 60 fps。
- [ ] 用 Qt Test + QuickTest 写模型单测与 QML 用例。
- [ ] 在 **RK3588** 上完成系统 bring-up（烧写镜像、配屏、调串口/网口），交叉编译 Qt 6.12.1 并部署 QML 应用（EGLFS/Wayland），配置 systemd 自启动、看门狗、字体、触摸与虚拟键盘。
- [ ] 说清楚 LGPL/GPL 许可对闭源嵌入式产品的影响。

### 1.3 技术栈与版本决策

| 项目 | 选择 | 说明 |
|---|---|---|
| Qt | 学习用 **6.12.1**（已装） | 量产建议评估官方 **LTS 版本**（长期支持），不要盲目追最新 |
| 构建 | **CMake + Ninja** | Qt 6 官方主推，`qt_add_qml_module` 集成最好 |
| UI | **Qt Quick + Qt Quick Controls (Basic 风格定制)** | 不用 Material/Universal 默认皮肤，自己定制才像“设备软件” |
| 后端 | C++20，分层：Transport / Domain / ViewModel | 见第 5 章架构 |
| 图表 | Qt Graphs（新）或 Qt Charts（成熟） | 注意许可差异，见 6.6 |
| 串口/总线 | Qt SerialPort / Qt SerialBus | 已安装 |
| 测试 | Qt Test + Qt Quick Test | 已安装 |

> 不要一上来就学 Qt Design Studio。它适合设计师做视觉稿和状态动画；你作为开发者，先用纯 QML + Creator 把机制搞懂，第 10 周后再用它做界面美化会更顺。

### 1.4 环境清单

**已具备（本机）**

- `D:/Qt/6.12.1/llvm-mingw_64` — Qt 库（主用 kit；同目录还有 `mingw_64`、`msvc2022_64`）
- `D:/Qt/Tools/llvm-mingw2217_64` — 与 Qt 6.12.1 配套的 llvm-mingw 工具链（clang++）
- `D:/Qt/Tools/QtCreator` — IDE / QML Profiler / qmllint（21.0.0）
- `D:/Qt/Tools/QtDesignStudio-4.1.1-lts` — 可视化设计（后期用）
- `D:/Qt/Tools/QtInstallerFramework` — 做 Windows 安装包（第 16 周用）
- `D:/Qt/Examples/Qt-6.12.1` — 官方示例，重点目录：`quick/`、`quickcontrols/`、`demos/`
- `E:/qml_learning/reference/RK3588-Linux使用指导文档.pdf` — 厂商 Linux 指导（SDK 编译、镜像烧写、DTS/屏幕配置、常见问题）

**建议补装（免费）**

| 工具 | 用途 | 链接 |
|---|---|---|
| com0com | Windows 虚拟串口对，没有硬件也能调串口 | https://sourceforge.net/projects/com0com/ |
| Wireshark | 抓 TCP/UDP，验证协议帧 | https://www.wireshark.org/ |
| Python + pyserial / asyncio | 写设备模拟器（比买硬件更可控） | https://www.python.org/ |
| Modbus Poll / Modbus Slave（试用）或 `pymodbus` | 第 11 周 Modbus 练习 | https://pymodbus.readthedocs.io/ |
| **RK3588 开发板（已有）** | 第 14~16 周真实部署 | 另需 12V 电源、Type-C 数据线、USB 转串口、网线；屏幕按板型选 MIPI/HDMI |
| **Linux 编译主机** | 编译厂商 SDK / 交叉编译 Qt | 厂商 SDK 官方要求 **Ubuntu 18.04 真机或 Windows 虚拟机**，内存 ≥ 16 GB（分配 ≥ 12 GB）、≥ 2 线程，磁盘 ≥ 150 GB。20.04/22.04 也能编，但 SDK 脚本和老工具可能需要打补丁；WSL2 可以编译，USB 烧写与串口调试不如物理机方便 |

> 板端准备清单（第 14 周前搞定）：板子 + 电源 + Type-C 数据线（烧写用）+ USB 转 TTL 串口线（调试用）+ 网线 + 屏幕/触摸 + 一张 8 GB 以上 SD 卡（做备份/救砖）。

---

## 2. 思维转换：Widgets 开发者最容易踩的坑

这一章建议反复看。QML 的难点不是语法，而是**范式**。

### 2.1 核心差异对照

| 维度 | Qt Widgets（你熟悉的） | QML / Qt Quick |
|---|---|---|
| 编程范式 | 命令式：创建对象、调 `setText()` | 声明式：描述「界面应该是什么样」，由绑定自动更新 |
| 布局 | `QHBoxLayout` / `QVBoxLayout` / `QGridLayout` | `anchors` + `Row/Column/Grid` + `QtQuick.Layouts` |
| 样式 | QSS 字符串 | 组件化 + `background/contentItem` 定制 + 主题单例 |
| 绘制 | `paintEvent` + `QPainter` | `Rectangle`/`Shape`/`Canvas`/`ShaderEffect`/自定义 `QQuickItem` |
| 数据 | `QAbstractItemModel` + `QTableView` | `ListModel` 或 C++ Model + `ListView/TableView`，delegate 声明式 |
| 事件 | `mousePressEvent` 重写 | `MouseArea`、`TapHandler`、`HoverHandler`、`Keys` |
| 对象生命周期 | `new/delete`、父子对象 | QML 引擎管理；`Component.onCompleted/onDestruction`，`Loader` 动态加载 |
| 线程 | `QThread` + 信号槽 | C++ 侧完全一样；**QML/UI 只能在主线程** |
| 调试 | 断点、`qDebug` | 断点、`console.log`、QML Profiler、`qmlformat/qmllint` |

### 2.2 七个高频坑（每条都给“正确做法”）

1. **用命令式赋值杀死绑定**
   ```qml
   // 错误：一旦执行 onClicked，width 与父级的绑定就永久断开
   Rectangle { width: parent.width * 0.5; onClicked: width = 300 }

   // 正确：用状态表达
   Rectangle {
       width: expanded ? parent.width : parent.width * 0.5
       property bool expanded: false
       onClicked: expanded = !expanded
   }
   ```
   记住：**给一个已绑定的属性赋值 = 断开绑定**。需要动态改值就用状态变量。

2. **把业务逻辑写进 QML**
   QML 里的 JS 没有类型、难测试、难复用、调试差。协议解析、CRC、重连策略、数据缓存一律 C++。判断标准：**如果这段代码需要单元测试，它就不该在 QML 里**。

3. **滥用 `setContextProperty` 暴露全局对象**
   它破坏静态检查、阻碍 QML 编译优化、命名冲突难查。正确做法：C++ 用 `QML_ELEMENT` / `QML_SINGLETON` 注册类型，QML 里 `import` 后直接实例化或引用单例。

4. **Model 通知不配对**
   `beginInsertRows/endInsertRows`、`beginResetModel/endResetModel` 必须成对，且行号语义正确；改字段要 `emit dataChanged(index, index, {Roles})`。否则界面不刷新，严重时崩溃。

5. **在子线程里改 Model 或 QML 属性**
   `QAbstractItemModel` 不是线程安全的，QML 对象有线程亲和性。工作线程只发信号，主线程落模型。

6. **在 delegate 里写重绑定 / 访问外部大对象**
   delegate 会被大量复用，里面每个绑定都参与求值。用 `required property` 接收模型角色，避免 `model.xxx` 动态查找，避免在 delegate 里做字符串拼接和函数调用。

7. **忽略 `id` 的作用域**
   组件内部的 `id` 外部不可见（这是封装，不是 bug）。要对外暴露就用 `property alias`；不要靠“全局 id”串页面。

### 2.3 建议先建立的三个直觉

- **绑定是图，不是语句**：属性之间形成依赖图，源头变，末端自动重算；你要设计的是「数据流」。
- **组件即 API**：写组件时先想清楚 `required property`、对外信号、默认尺寸，而不是先画 Rectangle。
- **C++ 提供能力，QML 提供表达**：C++ 回答“设备现在怎么样”，QML 回答“用户看到什么”。

---

## 3. 16 周路线总览

| 周 | 阶段 | 主题 | 动手项目 | 关键 API / 能力 |
|---|---|---|---|---|
| 1 | A. 语言与声明式 UI | QML 语法、绑定、信号、组件生命周期 | P1 绑定实验台 | `property`、`Binding`、`Connections`、`Component.onCompleted` |
| 2 | A | 布局、自适应、高 DPI | P2 响应式设备仪表盘外壳 | `anchors`、`Layouts`、`StackView`、`Shortcut` |
| 3 | A | 自定义组件、主题、Controls 定制 | P3 组件库 + 主题 | `property alias`、`required`、`background/contentItem`、单例 |
| 4 | B. 模型视图与 C++ | ListView / TableView / 代理模型 | P4 设备列表（假数据） | `ListModel`、delegate、`SortFilterProxyModel` |
| 5 | B | C++ 模型与服务层、类型注册 | P5 C++ DeviceModel + Service | `QAbstractListModel`、`QML_ELEMENT`、`QML_SINGLETON` |
| 6 | B | 应用框架、设置、国际化 | P6 多页应用骨架 | `StackView`、`QtCore.Settings`、`qsTr`、`qt_add_translations` |
| 7 | C. 通信与真实业务 | 串口、帧协议、粘包处理 | **P7 串口调试助手** | `QSerialPort`、状态机拆帧、CRC16、hex 视图 |
| 8 | C | TCP/UDP、心跳、重连、发现 | P8 网络设备客户端 | `QTcpSocket`、`QUdpSocket`、JSON、退避重连 |
| 9 | C | 实时曲线与渲染性能 | P9 四通道实时曲线 | Qt Graphs / Charts、降采样、批量刷新 |
| 10 | C | SQLite、日志、导出、OTA | P10 采集记录 + 固件升级 UI | `QtSql`、事务、分块传输、CRC |
| 11 | C | 线程模型、背压、总线协议 | P11 1 kHz 采集管线 + Modbus | `QThread`、环形缓冲、`QModbusClient` |
| 12 | D. 综合项目与上板实战 | 综合项目（一） | P12 DeviceConsole 设备接入 | 分层架构、插件式协议、模拟器 |
| 13 | D | 综合项目（二） | P13 DeviceConsole 监控/告警/历史 | 模型驱动、测试、CI |
| 14 | D | RK3588 bring-up、交叉编译 | P14a 系统/显示/串口/网络 + Qt 6.12.1 aarch64 | 镜像烧写、DTS、sysroot、交叉编译 |
| 15 | D | 上板部署、硬件接入 | P14b DeviceConsole 跑在板上 | EGLFS/Wayland、Mali、串口/网口、触摸 |
| 16 | D | 产品化、稳定性验收 | P14c 自启动/看门狗/72h/演示 | systemd、只读 rootfs、性能与许可 |

**时间分配建议（以每周 8 小时计）**

- 2 h 读官方文档 / 书（带着项目问题读，不要从头读到尾）
- 1 h 看视频（仅限新概念破冰）
- 4 h 写代码
- 1 h 写复盘笔记 + 打 git tag

---

## 4. 分阶段详细计划

> 统一要求：每个项目一个独立目录 `projects/0X-xxx`，用 CMake 工程；完成后打 tag（如 `p1-done`）；`README.md` 写「功能、运行方式、学到什么、遗留问题」。

### 阶段 A：语言与声明式 UI（第 1~3 周）

目标：完成从「命令式思维」到「绑定思维」的切换，能独立写出自适应、可复用、带主题的界面。

#### 第 1 周 · P1 绑定实验台

> 实现指导已就绪：`projects/01-bindings/01-binding实现指导.html`。按文档一步步手写，不要直接抄完整工程；卡住再展开文档里的参考代码。完成后跑 `qmllint` 并打 `git tag p1-done`。

**学什么**

- QML 文件结构、`import`、根元素、对象树、`id`
- 属性类型、`property` 自定义属性、`property alias`、`readonly property`
- 绑定（binding）与 `Binding` 元素、`Qt.binding()`、绑定被破坏的场景
- 信号与信号处理器、`Connections`、自定义 `signal`
- 组件生命周期：`Component.onCompleted` / `onDestruction`、`Component` 与 `Loader` 的初步认识
- 基础元素：`Item`、`Rectangle`、`Text`、`Image`、`MouseArea`

**做什么**

1. 温度换算器：一个数据源 `celsius`，华氏只读绑定；反向输入时只更新 `celsius`（体验“单一数据源 + 派生值”）。
2. 滑块 → 进度条 → 文本 → 颜色 的联动演示，要求**全程不写 `onValueChanged` 手动同步**。
3. 计数器 + 撤销，用 `ListModel` 记录历史（提前感受模型）。
4. 一个「绑定破坏」演示页：按钮分别用赋值和状态两种方式改宽度，把差异可视化。
5. 简单的 `Component.onCompleted` 打印顺序实验，理解对象创建时机。

**验收**

- 代码里除用户输入外，没有“为了同步 UI 而写的赋值”。
- 能口头解释：为什么 `width: parent.width` 之后再 `width = 100` 会永久断开。
- `qmllint` 无警告。

**参考**

- [First Steps with QML](https://doc.qt.io/qt-6/qmlfirststeps.html)
- [Property Binding](https://doc.qt.io/qt-6/qtqml-syntax-propertybinding.html)
- [QML Coding Conventions](https://doc.qt.io/qt-6/qml-codingconventions.html)
- 本地示例：`D:/Qt/Examples/Qt-6.12.1/quick/tutorials`

---

#### 第 2 周 · P2 响应式设备仪表盘外壳

> 实现指导已就绪：`projects/02-shell/02-shell实现指导.html`。按文档一步步手写，不要直接抄完整工程；完成后跑 `qmllint` 并打 `git tag p2-done`。

**学什么**

- `anchors` 的完整规则（锚定、margin、centerIn、fill）与使用边界
- `QtQuick.Layouts`：`RowLayout/ColumnLayout/GridLayout`、`Layout.fillWidth`、`Layout.preferredWidth`、`implicitWidth/Height`
- `Window`、`ApplicationWindow`、`Screen`、高 DPI 与缩放
- `StackView` 基础导航、`Drawer`、`ToolBar`
- `Shortcut`、`Keys`、焦点与 `FocusScope`
- `TextMetrics`、字体、`FontLoader`

**做什么**

做一个「设备上位机外壳」：

- 左侧导航（宽屏固定展开 / 窄屏变 `Drawer`）
- 顶部状态栏：设备连接指示灯、当前时间、用户/模式
- 中间 `StackView` 内容区 + 页面切换动画
- 底部状态提示条（可自动消失）
- 窗口从 1280×800 缩到 800×480 不重叠、不裁切
- 支持 `F1` 帮助、`Ctrl+1..4` 切页

**验收**

- 三种窗口尺寸截图对比无布局错乱。
- 所有尺寸/间距来自统一常量（为下周主题化做准备）。
- 能解释 `width` 与 `Layout.preferredWidth`、`implicitWidth` 的区别。

**参考**

- [Anchors](https://doc.qt.io/qt-6/qtquick-positioning-anchors.html)
- [Qt Quick Layouts](https://doc.qt.io/qt-6/qtquicklayouts-index.html)
- [ApplicationWindow](https://doc.qt.io/qt-6/qml-qtquick-controls-applicationwindow.html)
- 本地示例：`quick/responsivelayouts`、`quick/positioners`、`quick/layouts`

---

#### 第 3 周 · P3 组件库与主题

> 实现指导已就绪：`projects/03-components/03-components实现指导.html`。按文档一步步手写，不要直接抄完整工程；完成后跑 `qmllint` 并打 `git tag p3-done`。

**学什么**

- 组件设计：`required property`、`property alias`、对外 `signal`、默认属性
- Qt Quick Controls 定制：`background`、`contentItem`、`indicator`、`handle`
- 控件状态：`hovered/pressed/checked/enabled`，`ButtonGroup`
- 主题方案：QML 单例 `Theme.qml`（`pragma Singleton`）+ 调色板 + 字号/间距 token
- 图标：SVG 资源、字体图标（`FontLoader` + `Text`）
- 资源嵌入：`qt_add_qml_module` 的 `RESOURCES` / `.qrc`
- 组件文档：每个组件顶部用 QML 注释写 API

**做什么**

做 8 个组件并配一个展示页（类似简易 Storybook）：

`AppButton`、`IconButton`、`StatusLed`、`LabeledField`、`Card`、`SectionHeader`、`ConfirmDialog`、`Toast`

再加：

- `Theme.qml` 单例，支持 `dark` / `light` 切换
- `Theme.qml` 中集中管理颜色、圆角、间距、字号
- 组件内不允许出现硬编码颜色和魔法数字

**验收**

- 把主题从深色切到浅色，全部页面正确变色。
- 任一组件复制到新工程可直接用（无隐式外部依赖）。
- 组件 API 一眼能看懂（`required property` 明确、信号命名规范）。

**参考**

- [Customizing Qt Quick Controls](https://doc.qt.io/qt-6/qtquickcontrols2-customize.html)
- [Styles](https://doc.qt.io/qt-6/qtquickcontrols2-styles.html)
- [qt_add_qml_module](https://doc.qt.io/qt-6/qt-add-qml-module.html)
- 本地示例：`quickcontrols/`、`quick/shapes`

---

### 阶段 B：模型视图与 C++ 集成（第 4~6 周）

目标：打通「C++ 数据/能力 → QML 展示/交互」，建立可长期维护的分层结构。这是整套方案的核心阶段。

#### 第 4 周 · P4 设备列表（纯 QML 假数据）

> 实现指导已就绪：`projects/04-devicelist/04-devicelist实现指导.html`。按文档一步步手写（可复制第 3 周的 `Theme.qml` / `AppButton.qml` 复用），完成后跑 `qmllint` 并打 `git tag p4-done`。

**学什么**

- `ListView` / `GridView` / `TableView` 的差异与选择
- delegate 与 `required property`、`index`、`model` 角色访问
- `ListModel`、`append/remove/set`、`ListElement`
- `ItemSelectionModel`（TableView）、单选/多选
- `SortFilterProxyModel`（QML 侧）做搜索/过滤
- 滚动性能：`cacheBuffer`、`reuseItems`、delegate 复杂度
- 交互：`TapHandler`、`HoverHandler`、`ContextMenu`、`Keys`
- 空状态、加载状态、骨架屏

**做什么**

设备列表页：

- 1000 条模拟设备（名称、地址、状态、固件版本、最后在线）
- 搜索框实时过滤（名称/地址）
- 状态筛选（在线/离线/告警）+ 排序（名称/时间）
- 右键菜单（连接、断开、查看详情、删除）
- 多选批量操作
- 空结果与加载中状态
- 详情侧栏（`SplitView` 或 `Drawer`）

**验收**

- 1000 条数据滚动稳定 60 fps（Qt Creator QML Profiler 验证）。
- 搜索输入无卡顿（给自己定 < 100 ms）。
- 记录下「QML 侧过滤 1000 条已经变慢」的实测数据——引出第 5 周。

**参考**

- [Models and Views](https://doc.qt.io/qt-6/qtquick-modelviewsdata-modelview.html)
- [ListView](https://doc.qt.io/qt-6/qml-qtquick-listview.html)
- [TableView](https://doc.qt.io/qt-6/qml-qtquick-tableview.html)
- 本地示例：`quick/models`、`quick/views`、`quick/tableview`

---

#### 第 5 周 · P5 C++ DeviceModel + Service（关键周）

**学什么**

- C++ 类型注册：`QML_ELEMENT`、`QML_NAMED_ELEMENT`、`QML_SINGLETON`、`QML_UNCREATABLE`
- `Q_PROPERTY` + `NOTIFY`、`Q_INVOKABLE`、信号到 QML
- `QAbstractListModel`：`rowCount`、`data`、`roleNames`、`setData`、增删改的通知
- 所有权与生命周期：C++ 对象谁创建、谁销毁；`QQmlEngine::setObjectOwnership`
- `QSortFilterProxyModel`：自定义 `filterAcceptsRow`、`lessThan`
- 值类型与 `QVariant`、`Q_ENUM` 到 QML 的映射
- 为什么不用 `setContextProperty`；单例与依赖注入的取舍
- QML 侧 `Connections` 与 C++ 信号

**做什么**

把 P4 的数据层换成 C++：

1. `Device` 值类型（`Q_GADGET` 或 `QObject`，说清取舍）
2. `DeviceListModel : QAbstractListModel`，角色：`name/address/state/version/lastSeen`
3. `DeviceService`：模拟数据源（`QTimer` 随机状态变化），预留 `ITransport` 接口
4. `AppController` 单例：暴露 `deviceModel`、`connectDevice(id)`、`state`
5. `DeviceFilterProxyModel`：搜索 + 状态筛选 + 排序
6. QML 端只保留展示与调用，无任何过滤/排序逻辑

**验收**

- 10 万条数据，搜索响应 < 50 ms（用 `QElapsedTimer` 实测）。
- 增删改后视图立即正确刷新，无 QML 警告。
- 模型单测覆盖：插入、删除、`setData`、角色名。
- 能画清楚对象所有权关系图。

**参考**

- [C++ Models](https://doc.qt.io/qt-6/qtquick-modelviewsdata-cppmodels.html)
- [Defining QML Types from C++](https://doc.qt.io/qt-6/qtqml-cppintegration-definetypes.html)
- [Data Sharing](https://doc.qt.io/qt-6/qtqml-cppintegration-data.html)
- [Interacting with QML from C++](https://doc.qt.io/qt-6/qtqml-cppintegration-interactqmlfromcpp.html)
- [Context Properties（读一下为什么慎用）](https://doc.qt.io/qt-6/qtqml-cppintegration-contextproperties.html)

---

#### 第 6 周 · P6 多页应用骨架

**学什么**

- `StackView`：`push/pop/replace`、传递参数、返回拦截
- `QtCore.Settings`（Qt 6.5+，比 `Qt.labs.settings` 更正式）
- 国际化：`qsTr()`、`qt_add_translations`、动态切换语言
- 主题持久化、窗口几何持久化
- 日志面板（C++ 日志 → QML）、`MessageDialog`、`FileDialog`
- 应用信息、关于页、快捷键帮助
- 关闭确认与“最小化到托盘”（可选）

**做什么**

在 P5 基础上补全应用框架：

- 侧边导航 + 4 个页面：设备、监控、日志、设置
- 设置页：主题、语言、字号、刷新率、默认串口参数
- 中/英切换即时生效（不重启）
- 日志页：级别过滤、暂停滚动、清空、导出
- 关于页：版本、构建信息、许可声明
- 关闭时若有活动连接则确认

**验收**

- 重启后主题/语言/窗口大小/串口参数全部恢复。
- 切换语言无布局溢出（用最长英文/中文各测一遍）。
- `lupdate/lrelease` 流程能跑通。

**参考**

- [StackView](https://doc.qt.io/qt-6/qml-qtquick-controls-stackview.html)
- [QtCore Settings](https://doc.qt.io/qt-6/qml-qtcore-settings.html)
- [qt_add_translations](https://doc.qt.io/qt-6/qtlinguist-cmake-qt-add-translations.html)
- [Qt Quick Best Practices](https://doc.qt.io/qt-6/qtquick-bestpractices.html)

---

### 阶段 C：通信与真实业务（第 7~11 周）

目标：把「设备上位机」的真实问题逐个打透。**这 5 周的项目可以直接复用进你的工作项目**。

#### 第 7 周 · P7 串口调试助手（阶段核心）

**学什么**

- `QSerialPort` / `QSerialPortInfo`：枚举、打开、参数、错误处理
- `readyRead`、读缓冲、写队列、`bytesWritten`
- **帧协议设计**：`0xAA 0x55 | len(2, LE) | cmd(1) | payload | crc16(2)`
- 拆帧状态机：粘包、半包、噪声、超长帧丢弃
- 环形缓冲、数据限流（UI 刷新 30 Hz，而不是每字节刷新）
- HEX/ASCII 视图、时间戳、收发计数、日志落盘
- 定时发送、CRC 校验、错误统计
- 线程：串口读写在 worker 线程，UI 只收信号

**做什么**

一个能替代 SSCOM/XCOM 的串口工具：

1. 端口/波特率/数据位/校验/停止位/流控配置，热插拔刷新
2. ASCII / HEX 收发切换、自动换行、时间戳、发送回显
3. 定时发送（可配周期）、多条发送预设
4. 协议模式：按上面的帧格式解析，表格展示 cmd/payload/CRC 状态
5. 日志保存（带时间戳）、错误帧计数、清空/暂停
6. 状态栏：RX/TX 字节数、速率、错误数
7. 配套写一个**设备模拟器**（Python + pyserial，或 Qt 小程序），随机上报 + 应答

**验收**

- 用 com0com 虚拟串口，921600 波特率连续跑 30 分钟：无丢帧、UI 不卡、内存平稳。
- 人为制造半包/粘包/错误 CRC，解析器能正确恢复。
- 拔插 USB 转串口后能重新枚举并打开。

**参考**

- [Qt Serial Port](https://doc.qt.io/qt-6/qtserialport-index.html)
- 本地示例：`D:/Qt/Examples/Qt-6.12.1/serialport/`
- 协议参考：Modbus RTU 帧格式（不必实现协议，只看帧设计）

---

#### 第 8 周 · P8 网络设备客户端

**学什么**

- `QTcpSocket` 生命周期、`QAbstractSocket::SocketState`
- 心跳包、请求-响应匹配（seq id + 超时表）
- 指数退避重连、网络切换恢复
- `QUdpSocket` 广播发现（设备上线）
- JSON 协议（`QJsonDocument`）与二进制协议的选择
- 拆包：长度字段 + 缓冲；最大包限制
- 连接状态机：`Disconnected → Connecting → Handshaking → Online → Reconnecting`
- 可选：Qt SCXML 管理状态；Wireshark 验证

**做什么**

TCP 设备客户端：

1. 输入 IP/端口连接，或 UDP 广播自动发现局域网设备
2. 登录/握手、心跳（3 s）、超时（5 s）、断线自动重连（1/2/4/8 s 退避）
3. 请求-响应：`getStatus`、`setParam`、`reboot`，带超时与错误提示
4. 设备主动上报 → 更新模型
5. 网络面板：延迟、丢包/超时计数、当前状态、重连次数
6. 用 Python asyncio 写模拟服务端：支持随机断线、延迟、错误包

**验收**

- 服务端重启 / 拔网线 / 休眠唤醒 各 10 次，客户端均能自动恢复。
- 请求超时不泄漏（用 `QPointer`/定时器清理验证）。
- Wireshark 抓包能对上心跳与帧格式。

**参考**

- [Qt Network](https://doc.qt.io/qt-6/qtnetwork-index.html)
- [Qt State Machine](https://doc.qt.io/qt-6/qtscxml-index.html)
- 本地示例：`network/`、`network/torrent`（只看结构，不必全读）

---

#### 第 9 周 · P9 实时曲线与渲染性能

**学什么**

- Qt Graphs 2D/3D 与 Qt Charts 的能力/许可差异
- 数据管线：采集 → 环形缓冲 → 降采样 → 30 Hz 批量推给图
- 为什么**不能**每个采样点触发一次 QML 绑定
- 时间窗滚动、暂停/继续、缩放、游标读数、图例
- `Canvas` 自绘 vs 图表模块：什么时候自己画
- 性能测量：QML Profiler（绑定/绘制/内存）、帧率、CPU
- 导出 CSV

**做什么**

四通道实时曲线面板：

- 4 路 100 Hz 模拟信号（正弦 + 噪声 + 突变）
- 10 分钟滚动窗口，暂停后可缩放/拖动查看
- 十字游标显示各通道数值与时间
- 阈值线 + 越限高亮
- 导出当前窗口 CSV
- 对比实验：逐点 append vs 批量 replace，记录帧率/CPU 差异

**验收**

- 100 Hz × 4 通道，UI 稳定 ≥ 55 fps，CPU 占用可接受。
- 暂停/恢复无内存增长，切换页面图表正确释放。
- 附一份「优化前后」性能对比表。

**参考**

- [Qt Graphs](https://doc.qt.io/qt-6/qtgraphs-index.html)
- [Qt Charts](https://doc.qt.io/qt-6/qtcharts-index.html)
- [Qt Quick Performance](https://doc.qt.io/qt-6/qtquick-performance.html)
- 本地示例：`graphs/`、`charts/`

> 许可提醒：Qt Charts 历来是 GPLv3 / 商业双许可；Qt Graphs 的许可条款请以官方页面为准。闭源产品选型前务必确认，别到量产才发现问题。

---

#### 第 10 周 · P10 数据持久化 + 固件升级 UI

**学什么**

- `QtSql` + SQLite：连接、建表、预编译、事务、批量插入
- 分页查询、索引、时间范围过滤
- CSV/JSON 导出、大文件写入
- 日志轮转（按大小/日期）
- 文件分块传输协议、CRC32、断点续传、进度与失败重试
- `QStandardPaths`、路径与权限
- `QCryptographicHash`、固件版本比较

**做什么**

在 P9 基础上：

1. 采集会话表、采样表、告警表（SQLite）
2. 历史查询页：时间范围 + 通道 + 分页，图表回放
3. 导出 CSV，100 万行不阻塞 UI（worker + 进度）
4. 固件升级页：选择文件 → 校验 → 分块下发 → 进度 → 失败重试 → 结果
5. 日志轮转与「打开日志目录」

**验收**

- 100 万行插入 < 10 s（事务 + 预编译）。
- 分页查询 < 100 ms。
- 升级中途拔线，重连后可续传或安全回滚。

**参考**

- [Qt SQL](https://doc.qt.io/qt-6/qtsql-index.html)
- 本地示例：`sql/`、`quick/localstorage`（了解 QML 本地存储的边界）

---

#### 第 11 周 · P11 1 kHz 采集管线 + 总线协议（选一）

**学什么**

- `QThread` 两种用法：子类 vs `moveToThread`（推荐后者）
- 工作线程 → 主线程的数据通道：队列信号、环形缓冲、批量投递
- 背压策略：丢弃最旧 / 合并 / 降采样
- 线程退出与资源释放（`quit/wait`、`deleteLater`）
- 性能定位：锁、拷贝、分配、日志
- 可选总线：Modbus RTU/TCP（`QModbusClient`）、CAN（`QtSerialBus`）、USB HID（hidapi 封装）

**做什么**

1. 模拟 8 通道 1 kHz 采集，worker 线程生成/解析，主线程 30 Hz 更新 UI
2. 环形缓冲 + 统计（生产/消费速率、丢弃数）
3. 压测：故意让 UI 卡 200 ms，验证不丢关键数据、内存不爆
4. 任选其一：
   - Modbus：读 10 个保持寄存器，周期 100 ms，异常码处理
   - CAN：用 `QCanBus` + `virtualcan` 插件收发
   - USB HID：hidapi 读报文，封装为 `ITransport`（三种 USB 形态见 6.7）

**验收**

- 1 kHz 连续 1 小时：UI 60 fps、内存曲线平稳、线程干净退出。
- 能说清「为什么模型更新必须回主线程」「背压丢哪一类数据」。

**参考**

- [QThread](https://doc.qt.io/qt-6/qthread.html)
- [Qt SerialBus](https://doc.qt.io/qt-6/qtserialbus-index.html)
- [QModbusClient](https://doc.qt.io/qt-6/qmodbusclient.html)
- 本地示例：`serialbus/`、`corelib/threads`

---

### 阶段 D：综合项目与 RK3588 上板实战（第 12~16 周）

> 这一阶段的目标不是「在板子上跑个 demo」，而是把前 11 周的能力收束成一台**能上电自启、断网自恢复、连续跑 72 小时**的设备监控终端。桌面端和板端共用同一套 QML/C++ 代码，只换平台插件和部署方式。

#### 第 12~13 周 · P12/P13 综合项目 DeviceConsole（桌面完成）

见第 5 章架构。要求：

- QML 层零协议、零线程、零数据库代码
- C++ 分层清晰，`ITransport` 可替换（串口/TCP/UDP/模拟器）
- 协议以插件/策略方式接入，新增一种设备不改 UI
- 有设备模拟器，可无硬件演示
- 有测试：模型单测 + 关键 QML 用例
- 有 CI（GitHub Actions / Jenkins 均可）：构建 + 测试 + qmllint
- **分辨率自适应**：至少在 1280×800 和 1200×1920（竖屏）两种尺寸下不重叠

**两个里程碑**

| 里程碑 | 内容 | 验收 |
|---|---|---|
| M1（第 12 周末） | 设备发现、连接、参数读写、状态展示 | 串口 + TCP 各接一台模拟设备，稳定 2 小时 |
| M2（第 13 周末） | 实时监控、告警、历史、日志、OTA、设置 | 全流程演示脚本可复现；异常场景有提示 |

---

#### 第 14 周 · P14a RK3588 bring-up 与交叉编译

**本周目标**：板子能启动、屏幕能亮、串口能登录，桌面上写的 QML 能全屏显示在板子上。

**先确认（很重要）**

- 你的板型是文档中的哪一种：`RD-RK3588`、`DR4-RK3588`、`RD-BOX-RK3588` 还是 `RP-RK3588s`？不同板型的接口、DTS、烧写方式不同。**本项目已确认是 `RD-RK3588`**，对应 `BoardConfig-rd-rk3588-*.mk`（或多 dtb 版 `BoardConfig-multi-dtb-rd-rk3588-*.mk`）与 `kernel/arch/arm64/boot/dts/rockchip/rd-rk3588.dts`。
- 屏幕：MIPI DSI（文档示例为 8 寸 1200×1920、10 寸 1200×1920 等）、eDP（13.3/15.6 1920×1080）还是 HDMI？触摸是电容还是电阻？
- 厂商资料包是否齐全：SDK 源码、Debian/Ubuntu 根文件系统、`DriverAssitant_v5.1.1`、`RKDevTool_Release_v2.92`（版本必须匹配，PDF 第 7 章明确要求）。

**学什么**

- 厂商 Linux SDK 结构：`build.sh init` 选择 `BoardConfig-*-debian.mk` / `-ubuntu.mk` / `-buildroot.mk`，`./build.sh` 全量编译，`rockdev/update-*.img` 整包
- 烧写链路：Type-C OTG + 升级键 + Loader 模式；`MiniLoaderAll.bin`、`parameter.txt`、`boot.img`、`uboot.img` 的作用
- 屏幕配置：修改 `kernel/arch/arm64/boot/dts/rockchip/rd-rk3588.dts`，只保留一个 `#include "rp-lcd-...dtsi"`；HDMI 则通常免配置
- aarch64 交叉编译：工具链、sysroot、Qt 6.12.1 `configure`、`qt-cmake`/toolchain 文件
- 渲染后端：RK3588 的 Mali-G610 + 厂商 `libmali`；EGLFS（GBM/KMS）与 Wayland 的取舍
- 调试：`QSG_INFO=1`、`QT_LOGGING_RULES`、`strace`、`gdbserver`

**做什么**

1. 备份原厂镜像和分区表；记录板型、屏幕型号/分辨率/触摸类型、调试串口波特率
2. 用厂商工具烧写 Debian 或 Ubuntu（优先较新的 rootfs；如果只有 Ubuntu 18.04，先确认 glibc 版本）。注意 PDF 6.3 的硬性命名：Debian 放 `debian/linaro-rootfs.img`、Ubuntu 放 `ubuntu/ubuntu-rootfs.img`
3. **按 PDF 第 6 章要求，先用 `./build.sh` 全量编一次 buildroot**（避免后续缺工具链依赖），再切到 Debian/Ubuntu 配置
4. 调试串口登录；配置网络（DHCP 或静态 IP）、SSH、NTP；能 `scp/rsync` 传文件
5. 按 PDF 6.2 点亮屏幕（改 DTS → `./build.sh kernel` → 烧 `boot.img`），或直接接 HDMI
6. 用 `glmark2-es2` / `es2_info`（镜像自带的话）验证 GPU；记录 `QSG_INFO=1` 输出
7. 准备 sysroot：从板子 rootfs 或厂商 rootfs 提取，保证 glibc/ABI 一致
8. 交叉编译 Qt 6.12.1（至少 qtbase、qtdeclarative、qtquickcontrols2、qtserialport、qtserialbus、qtcharts 或 qtgraphs、qtsvg、qtvirtualkeyboard），安装到 sysroot 的 `/opt/qt6`
9. 用 `qt-cmake` 编译一个 `HelloRK3588` QML，`rsync` 到板子，`-platform eglfs` 全屏运行
10. 写 `docs/rk3588-bringup.md`：镜像版本、分区、屏幕参数、环境变量、踩坑记录

**验收**

- 板子冷启动进入系统，SSH 可登录，网络通
- `HelloRK3588` 全屏显示，触摸可用；`QSG_INFO=1` 能看到 GPU/EGL 后端
- 记录：分辨率、刷新率、冷启动时间、CPU/GPU 温度、可用内存
- 断电重启 3 次仍能进系统

**风险与备选（务必提前想好）**

- **glibc 太旧**：Qt 6.12.1 对 glibc 有最低要求。若厂商只有 Ubuntu 18.04 且无法升级，优先换 Debian 12 / Ubuntu 22.04 rootfs，或改用与 rootfs 匹配的 Qt 6.8 LTS，或自建 Buildroot/Yocto。不要硬把新 Qt 塞进老 rootfs。
- **交叉编译 Qt 时间超预期**：允许「先用板载/apt 的 Qt 6.x 跑通 UI，再补 6.12.1」；但最终交付文档要写清板端 Qt 版本。
- **libmali 只支持 Wayland**：直接用 Weston + `QT_QPA_PLATFORM=wayland`，不要死磕 EGLFS。
- **屏幕点不亮**：先确认 DTS 只选中了一个 panel、分辨率/时序与实物一致，再查供电和背光。

**参考**

- 本地 PDF：第 3 章（SDK 环境）、第 5 章（源码获取）、第 6 章（源码编译/屏幕/文件系统）、第 7 章（烧写）、第 12 章（源码路径）
- [Qt for Embedded Linux](https://doc.qt.io/qt-6/embedded-linux.html)
- [Configure a Linux Device](https://doc.qt.io/qt-6/configure-linux-device.html)
- [Qt Deployment](https://doc.qt.io/qt-6/linux-deployment.html)
- [Rockchip open source](https://github.com/rockchip-linux)、[Radxa Rock 5B 文档](https://docs.radxa.com/en/rock5/rock5b)（通用参考，板级细节以厂商资料为准）

---

#### 第 15 周 · P14b 部署联调与硬件接入

**本周目标**：DeviceConsole 在板子上真正接上设备，触摸、串口、网口、曲线、告警都可用。

**学什么**

- 部署布局：`/opt/deviceconsole/{bin,lib,qml,plugins}` + `qt.conf` + `LD_LIBRARY_PATH`
- 平台插件切换：`eglfs` / `wayland` / `linuxfb` / `QT_QUICK_BACKEND=software`
- 触摸：`libinput`（Wayland/EGLFS）、`tslib`（电阻屏）、旋转与坐标映射
- 串口/RS485：`/dev/ttyS*`、`/dev/ttyUSB*`、`dialout` 权限、udev 固定设备名、RS485 方向控制
- 网口：静态 IP、TCP/UDP、断线重连、NTP 对时
- 系统指标：`/sys/class/thermal/thermal_zone*/temp`、`/proc/stat`、`/proc/meminfo`、`QStorageInfo`
- 屏幕亮度：`/sys/class/backlight/*/brightness`；GPIO：`libgpiod`（可选）
- systemd：`Restart=always`、`After=network.target`、启动依赖

**做什么**

1. 把 DeviceConsole 交叉编译、部署到板子，`-platform eglfs` 或 Wayland 全屏启动
2. 接设备（没有硬件就用模拟器 + USB-RS485/USB-TTL）：
   - RS485/Modbus RTU 接 MCU 或温湿度/继电器模块
   - 网口 TCP/UDP 接 PC 模拟器
   - 本地 CPU/GPU 温度、负载、磁盘作为附加数据源
3. 按实际屏幕适配：1200×1920 竖屏或 1920×1080 横屏；字号、间距、触摸热区、软键盘
4. 设置页接入真实串口参数、网络参数、亮度、主题、语言
5. 配置 systemd 服务和看门狗；测试拔串口、拔网线、`systemctl restart`
6. 记录板端帧率、CPU/GPU 温度、内存、启动时间

**验收**

- 上电 → 全屏 UI → 自动连接 → 曲线/告警/历史/设置全流程可用
- 触摸准确；UI 稳定 ≥ 30 fps（目标 60）
- 拔插串口、断网、重启服务后自动恢复
- 连续运行 24 小时无崩溃、无内存增长

**参考**

- 本地 PDF：第 12 章（源码路径）、第 14 章（OTG 模式切换、摄像头预览）
- [Qt for Embedded Linux](https://doc.qt.io/qt-6/embedded-linux.html)
- [Qt Virtual Keyboard](https://doc.qt.io/qt-6/qtvirtualkeyboard-index.html)
- libgpiod / SocketCAN / Modbus 官方文档

> 可选加分：用 PDF 14.1 的 GStreamer 命令接 AHD 摄像头，在 QML 里做一路视频预览（`VideoOutput` + QtMultimedia，或自定义 `QQuickFramebufferObject`）。这不影响主线，做不出来可以砍。

---

#### 第 16 周 · P14c 产品化与验收

**本周目标**：从「能跑」变成「能交付」：断电自恢复、只读系统、看门狗、部署手册、演示视频。

**学什么**

- 只读 rootfs + 可写数据分区（`/var/lib/deviceconsole` 存 SQLite/日志/配置）
- 看门狗：`/dev/watchdog`、systemd `RuntimeWatchdogSec`、应用心跳
- 启动优化：`qmlcachegen`、首屏延迟加载、裁剪 systemd 依赖、并行启动
- OTA：厂商整包升级（RKDevTool/SD 卡）与应用级升级的边界；A/B 分区思路
- 许可合规：Qt LGPL 动态链接、libmali/厂商 SDK/字体许可
- 交付物：部署手册、接线图、验收清单、演示脚本和视频

**做什么**

1. 数据分区与日志轮转；rootfs 只读（或 overlayfs），断电不损坏数据库
2. 看门狗 + 断电重启 20 次；异常进程自动拉起
3. 冷启动计时并优化（目标 < 10 s，按实测写报告）
4. 打 release 包：二进制 + Qt 库 + QML + 字体 + 插件 + `qt.conf` + systemd unit
5. 写《RK3588 部署手册》：烧写、依赖、环境变量、平台插件、故障排查、恢复出厂
6. 录 3~5 分钟演示：上电自启、设备接入、实时曲线、告警、历史、设置、断电恢复
7. 列许可清单，确认动态链接与可替换性

**验收**

- 断电重启后自动进入应用并恢复连接
- 72 小时拷机：无崩溃、无内存增长、温度正常（建议 < 80℃）
- 演示视频 + 部署手册 + 验收清单齐全
- 能解释每个环境变量/平台插件/系统服务的作用，而不是「照着抄能跑」

**参考**

- 本地 PDF：第 7~9 章（烧写 uboot/内核）、第 13 章（SD 卡升级）
- [Qt Deployment](https://doc.qt.io/qt-6/linux-deployment.html)
- systemd `watchdog` / `systemd.service` 手册

---

## 5. 综合项目：DeviceConsole 架构蓝图

### 5.1 分层

```text
┌──────────────────────────── QML（View）────────────────────────────┐
│  Pages / Components / Theme / i18n                                 │
│  只做：展示、动画、输入、导航。禁止：协议、线程、SQL、CRC           │
└───────────────▲──────────────────────────────────┬─────────────────┘
                │ 属性绑定（状态）                  │ Q_INVOKABLE（命令）
┌───────────────┴──────────────────────────────────▼─────────────────┐
│ ViewModel（QObject）                                                │
│  DeviceListModel / ConnectionVM / MonitorVM / HistoryVM             │
│  职责：把领域状态翻译成 UI 状态；参数校验；错误文案                 │
└───────────────▲──────────────────────────────────┬─────────────────┘
                │ 信号                              │ 调用
┌───────────────┴──────────────────────────────────▼─────────────────┐
│ Domain / Service                                                    │
│  DeviceManager / Session / ProtocolCodec / AlarmService / OtaService│
│  职责：业务规则、协议编解码、状态机、重试策略                       │
└───────────────▲──────────────────────────────────┬─────────────────┘
                │ 数据/事件                         │ 发送
┌───────────────┴──────────────────────────────────▼─────────────────┐
│ Transport（抽象接口 ITransport）                                    │
│  SerialTransport / TcpTransport / UdpTransport / ModbusTransport    │
│  / MockTransport                                                    │
│  职责：字节流收发、连接管理。不含业务语义                           │
└─────────────────────────────────────────────────────────────────────┘
```

**边界规则（贴在显示器上）**

1. QML 不 `import` 任何通信/数据库模块。
2. Transport 不认识「设备」，只认识字节和连接状态。
3. Domain 不依赖 QML，可被纯 C++ 测试。
4. ViewModel 是唯一对 QML 暴露的层，模型驱动而非“查询式拉取”。
5. 单例只允许 `AppController`、`Settings`、`Logger` 这类应用级对象。

### 5.2 目录结构

```text
qml_learning/
├── CMakeLists.txt
├── README.md
├── docs/                      # 每周笔记、架构决策记录（ADR）
├── projects/                  # P1~P13 练习工程 + P14 上板产物（独立可运行）
│   ├── 01-bindings/
│   ├── 02-shell/
│   ├── ...
│   ├── 13-device-console/
│   └── 14-rk3588/             # HelloRK3588、toolchain 文件、部署脚本、systemd unit
├── src/                       # 综合项目源码
│   ├── main.cpp
│   ├── app/                   # AppController、启动、日志
│   ├── domain/                # Device、Protocol、Alarm、Ota
│   ├── transport/             # ITransport 及各实现
│   ├── viewmodels/            # DeviceListModel、ConnectionVM...
│   └── platform/              # 串口枚举、路径、系统信息
├── qml/
│   ├── Main.qml
│   ├── pages/
│   ├── components/
│   ├── dialogs/
│   └── theme/Theme.qml        # pragma Singleton
├── tests/
│   ├── tst_devicemodel.cpp
│   └── qml/tst_main.qml
└── tools/
    └── device_simulator/      # Python / Qt 模拟设备
```

> 每个练习项目目录里都有一份 `<序号>-<英文短名>实现指导.html`（如 `projects/01-bindings/01-binding实现指导.html`）：写明步骤、知识点、检查点与验收标准，代码自己手写，卡住再展开里面的参考实现。

### 5.3 工程骨架（参考骨架，建议自己敲一遍）

`CMakeLists.txt`：

```cmake
cmake_minimum_required(VERSION 3.21)
project(DeviceConsole VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 写 6.8 是为了兼容板端可能只有 6.8 的情况；本机 6.12.1 满足该要求。
find_package(Qt6 6.8 REQUIRED COMPONENTS
    Quick QuickControls2 SerialPort Network Sql Test)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(DeviceConsole src/main.cpp)

qt_add_qml_module(DeviceConsole
    URI DeviceConsole
    VERSION 1.0
    QML_FILES
        qml/Main.qml
    SOURCES
        src/app/AppController.h
        src/app/AppController.cpp
        src/viewmodels/DeviceListModel.h
        src/viewmodels/DeviceListModel.cpp
    # 图片、字体、图标等非 QML 资源放这里（也可以继续用 .qrc）
    # RESOURCES assets/icons/home.svg
)

target_link_libraries(DeviceConsole PRIVATE
    Qt6::Quick Qt6::QuickControls2 Qt6::SerialPort Qt6::Network Qt6::Sql)
```

> 说明：`qt_add_qml_module` 会把 `QML_FILES` 里的**文件名注册为 QML 类型**（放在子目录只影响资源路径，不影响类型名），并自动生成 `qmldir`、`*.qmltypes`；这正是 `loadFromModule("DeviceConsole", "Main")` 能工作的原因。上面的骨架已在本机 Qt 6.12.1 上实际编译通过。

`src/main.cpp`：

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setOrganizationName("YourCompany");
    QGuiApplication::setApplicationName("DeviceConsole");

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, [] { QCoreApplication::exit(-1); },
                     Qt::QueuedConnection);
    engine.loadFromModule("DeviceConsole", "Main");
    return app.exec();
}
```

C++ 单例 + 属性（Qt 6 写法）：

```cpp
#include <QObject>
#include <QtQml/qqmlregistration.h>

class AppController : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(State state READ state NOTIFY stateChanged)

public:
    enum State { Disconnected, Connecting, Online };
    Q_ENUM(State)

    State state() const { return m_state; }
    Q_INVOKABLE void connectToDevice(const QString &address) { /* 调用 Service */ }

signals:
    void stateChanged();

private:
    State m_state = Disconnected;
};
```

QML 里：

```qml
import DeviceConsole

Text {
    text: AppController.state === AppController.Online ? qsTr("在线") : qsTr("离线")
}
```

### 5.4 协议与模拟器建议

- 统一帧：`magic(2) | version(1) | cmd(1) | seq(2) | len(2) | payload | crc16(2)`
- 上行：设备主动上报（状态、采样、告警）
- 下行：请求-响应（读参数、写参数、升级、重启）
- 每条请求带 `seq`，超时重发不超过 3 次
- 模拟器支持：正常上报、随机断线、错误 CRC、延迟、慢响应、半包发送
- 模拟器与真实设备共用同一份协议文档；协议变更先改文档

---

## 6. 嵌入式落地专题

### 6.1 平台与渲染后端

| 场景 | 平台插件 | 说明 |
|---|---|---|
| 有 GPU、无桌面 | `eglfs` | 最常见，直接 KMS/EGL。RK3588（Mali-G610）需厂商 `libmali` 支持 |
| Wayland 合成器 | `wayland` | 多窗口/多应用 |
| 无 GPU | `linuxfb` / `eglfs` + `QT_QUICK_BACKEND=software` | 软件渲染，注意帧率 |
| Windows 上位机 | `windows` | 开发调试主力 |

环境变量速查：

```bash
export QT_QPA_PLATFORM=eglfs          # 或 wayland / linuxfb
export QT_QPA_EGLFS_KMS_CONFIG=/etc/qt/kms.json
export QT_QUICK_BACKEND=software      # 无 GPU 时
export QSG_INFO=1                     # 打印渲染后端信息
export QSG_RENDER_LOOP=basic          # 渲染异常时排查（默认 threaded）
```

### 6.2 交叉编译两条路

1. **Boot to Qt / Qt for Device Creation**：官方预构建镜像 + 工具链，最快出效果，商业授权。官方镜像对 RK3588 支持有限，多半要自己做板级适配。
2. **自建**：Yocto（`meta-qt6`）或 buildroot，产出 SDK 后用 CMake toolchain file 构建。适合量产、可控。
3. **厂商 SDK + 自己编 Qt**（本项目走这条）：直接用厂商 Debian/Ubuntu rootfs，从同一份 rootfs 抽 sysroot，交叉编译 Qt 6.12.1 装进 `/opt/qt6`。风险最低、可控性最高，代价是要自己解决依赖和编译时间。

不管哪条路，注意：

- 目标板与主机的 Qt 版本、编译器 ABI 必须一致
- QML 模块需要随程序部署（`qt_add_qml_module` 会处理大部分）
- 中文字体必须打包，否则现场全是方块
- 触摸板要设置 `QT_QPA_EGLFS_PHYSICAL_WIDTH/HEIGHT` 或 `QT_SCALE_FACTOR`

### 6.3 RK3588 具体路径（本项目采用）

> 依据 `reference/RK3588-Linux使用指导文档.pdf` + 实际板型。板型不同，DTS、屏幕、烧写细节不同，通用步骤一致。

**第一步：确认板型与屏幕**

| 你要确认的 | 为什么 |
|---|---|
| 板型（RD / DR4 / RD-BOX / RP-RK3588s） | 决定 `BoardConfig-*.mk`、DTS、接口布局 |
| 屏幕接口（MIPI DSI / eDP / HDMI）与分辨率 | 决定 `rp-lcd-*.dtsi` 包含哪一个；PDF 示例有 8 寸/10 寸 1200×1920 竖屏、13.3/15.6 1920×1080 |
| 触摸类型（电容 I2C / USB / 电阻） | 决定 `libinput` 还是 `tslib` |
| 调试串口波特率（通常 1500000 或 115200） | 板子起不来时唯一的救命通道 |

**第二步：编译并烧写系统镜像（PDF 第 3、5、6、7 章）**

```bash
# 在 Ubuntu 主机（不是 Windows）上
./build.sh init                       # 选择 BoardConfig-*-debian.mk / -ubuntu.mk
# 配屏：编辑 kernel/arch/arm64/boot/dts/rockchip/rd-rk3588.dts，只保留一个 #include "rp-lcd-....dtsi"
./build.sh                            # 全量编译，产物在 rockdev/
# Windows 端用 DriverAssitant + RKDevTool 加载 update-*.img 整包烧写
```

- 烧写前先**备份原厂镜像和分区表**，记下 `parameter.txt` 分区布局
- 只改内核后可以只烧 `boot.img`，不必全量
- 烧写工具版本必须与文档要求匹配（PDF 7.1/7.2 明确写了版本号）

**第三步：抽 sysroot + 交叉编译 Qt 6.12.1**

```bash
# 1) 用板子自己的 rootfs 做 sysroot（保证 glibc 一致）
rsync -a root@<board>:/usr/include ./sysroot/usr/
rsync -a root@<board>:/usr/lib     ./sysroot/usr/
rsync -a root@<board>:/lib         ./sysroot/lib

# 2) 写 toolchain file（aarch64-linux-gnu-g++ 或厂商 SDK 自带工具链）
#    CMAKE_SYSROOT=./sysroot
#    CMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER / LIBRARY=ONLY / INCLUDE=ONLY

# 3) 配置并编译（砍掉不需要的模块，否则要编很久）
../qt-everywhere-src-6.12.1/configure \
  -release -opensource -confirm-license \
  -prefix /opt/qt6 -sysroot ./sysroot \
  -xplatform linux-aarch64-gnu-g++ \
  -opengl es2 -eglfs -no-xcb -no-openssl \
  -skip qtwebengine -skip qt3d -skip qtdatavis3d \
  -nomake examples -nomake tests
# 需要视频预览（第 15 周加分项）就别 skip qtmultimedia；其余按需保留
cmake --build . --parallel
cmake --install .
```

- 至少要包含：`qtbase`、`qtdeclarative`、`qtquickcontrols2`、`qtserialport`、`qtserialbus`、`qtsvg`、`qtvirtualkeyboard`、`qtcharts`（或 `qtgraphs`）
- 编译机建议 16 GB 内存 + 8 核以上，全量编译按小时算；先用最小模块集合跑通，再按需加
- 装到 sysroot 后，用 `qt-cmake`（sysroot 里的版本）验证一个最小 QML 工程

**第四步：在板子上运行**

```bash
scp -r DeviceConsole root@<board>:/opt/deviceconsole/
ssh root@<board>
export QT_QPA_PLATFORM=eglfs
export QSG_INFO=1
/opt/deviceconsole/bin/DeviceConsole
```

**常见坑（按出现频率排序）**

| 现象 | 原因 / 处理 |
|---|---|
| 启动报 `libQt6Core.so.6: version GLIBCXX_3.4.xx not found` | 工具链的 libstdc++ 比板端新，改用板端同版本工具链或静态链接 libstdc++ |
| 屏幕全黑但程序在跑 | DTS 没选中面板、背光没开、`QT_QPA_PLATFORM` 不对 |
| EGLFS 报 `EGL not available` | `libmali` 路径/版本不匹配，或只支持 Wayland → 换 `QT_QPA_PLATFORM=wayland` |
| 中文全是方块 | 字体没打包或 `fontconfig` 缓存没生成；把 `.ttf` 放 `/usr/share/fonts` 并 `fc-cache -fv` |
| 触摸坐标错位/反向 | 屏幕旋转与触摸矩阵不一致；EGLFS 下用 `QT_QPA_EGLFS_PHYSICAL_WIDTH/HEIGHT` + `libinput` 校准 |
| 串口打不开 | 用户不在 `dialout` 组、设备名不固定（写 udev 规则）、RS485 方向脚没控 |
| 一跑就 OOM | 板端内存小 + QML 缓存太大；裁剪页面、`Loader` 异步、减小图片 |

### 6.4 启动与运行

- systemd 服务：`After=network.target`、`Restart=always`、`WatchdogSec`
- 只读 rootfs + 可写数据分区（日志、数据库）
- 启动画面：`QT_QPA_EGLFS_ALWAYS_SET_MODE`、自定义 splash
- 关机/重启前保存状态，避免数据库损坏

### 6.5 性能要点（嵌入式尤其重要）

- 首屏只加载必要页面，其余 `Loader { asynchronous: true }`
- 图片使用合适分辨率，避免运行时大图缩放
- 列表 delegate 保持简单；`cacheBuffer` 适度
- 数据用 C++ 缓冲 + 定时批量刷新，绝不逐点绑定
- 动画优先 `transform`（`x/y/scale/rotation/opacity`），避免触发重排
- 用 `qmlcachegen`（`qt_add_qml_module` 默认已启用）减少启动解析
- 用 QML Profiler 找“绑定求值最多”和“绘制最慢”的项

### 6.6 许可合规（务必提前确认）

| 模块 | 许可（概括） | 闭源产品注意 |
|---|---|---|
| Qt Core/Gui/Quick/Network/SerialPort | LGPLv3 或商业 | 动态链接 + 允许替换 Qt 库；静态链接需商业授权或提供目标文件 |
| Qt Charts | GPLv3 或商业 | 闭源分发通常需要商业授权 |
| Qt Graphs | 以官方许可页为准 | 选型前核对 |
| Qt Virtual Keyboard | GPLv3 或商业 | 同上 |
| Boot to Qt | 商业 | 量产设备需授权 |
| 厂商 SDK / rootfs（Rockchip Debian/Ubuntu） | 各组件许可混杂（GPL/LGPL/非自由固件） | 只取需要的组件；`libmali` 等 GPU 二进制需确认再分发条款 |
| 中文字体（思源黑体/Noto） | OFL / Apache 等 | 可随应用分发，保留许可文件 |

> 以上只是学习阶段的提醒，正式项目请让法务/采购核对 Qt 官方许可页与你的链接方式。

### 6.7 USB 接入的三种形态（选型先确认固件）

你提到 USB，实际项目里通常是下面三类之一，别混为一谈：

| 形态 | 设备侧 | 上位机方案 | 适用场景 | 注意点 |
|---|---|---|---|---|
| **USB CDC / ACM**（虚拟串口） | 固件实现 CDC 类 | **`QSerialPort` 直接用**（Windows 出 COM 口，Linux 出 `/dev/ttyACM*`） | 数据量中等、协议简单、想复用串口代码 | 驱动/枚举稳定；Linux 需 `dialout` 权限或 udev 规则 |
| **USB HID** | 自定义 HID 报告 | **hidapi**（跨平台）封装成 `ITransport`；Qt 无官方 HID 模块 | 控制命令、小数据量、免驱 | 报告描述符、64 字节包长、读写超时、拔插重枚举 |
| **USB Bulk / WinUSB / libusb** | 厂商自定义 | libusb / WinUSB，封装成异步读写 + 完成回调 | 图像、固件、高吞吐 | Windows 需驱动（WinUSB/libusbK）；Linux 需 udev 规则；注意带宽与缓冲 |

实践建议：

- 先看设备固件用的是哪种 USB 类，再决定上位机方案；**不要默认“USB = 串口”**。
- 无论哪种，最终都实现同一个 `ITransport` 接口（`open/close/write` + `dataReceived/errorOccurred`），UI 与协议层不变。
- 热插拔要做防抖：Windows 的 `WM_DEVICECHANGE`、Linux 的 udev/netlink，或简单定时轮询设备列表。
- HID/Bulk 的读写放到工作线程，避免阻塞 UI；注意取消与超时。
- Linux 下非 root 访问 USB，需要写 udev 规则（`SUBSYSTEM=="usb"` + `MODE="0666"` 或用户组）。

参考：hidapi https://github.com/libusb/hidapi ，libusb https://libusb.info/ ，Qt SerialPort https://doc.qt.io/qt-6/qtserialport-index.html

---

## 7. 调试、性能与质量

### 7.1 工具

| 工具 | 用途 |
|---|---|
| Qt Creator 调试器 | QML/JS 断点、C++ 断点、混合调用栈 |
| **QML Profiler** | 绑定、信号、绘制、内存、帧率；定位卡顿第一工具 |
| `qmllint` | 静态检查（未定义属性、类型错误、绑定问题） |
| `qmlformat` | 统一格式 |
| `qml` 运行时 | 不建工程直接跑单个 QML 文件 |
| GammaRay | 运行时对象树/属性/信号窥探（KDAB，免费） |
| `QSG_INFO=1` | 查看渲染后端与线程 |
| `QT_LOGGING_RULES="qt.qml.binding.removal.info=true"` | 找出被意外断开的绑定 |
| Wireshark | 网络协议验证 |
| Serial Port Monitor / 串口助手 | 串口对拍 |

### 7.2 性能检查清单（每个项目过一遍）

- [ ] 没有在 `onXxxChanged` 里手动同步 UI
- [ ] delegate 使用 `required property`，无动态 `model.xxx` 查找
- [ ] 列表数据来自 C++ 模型，不在 QML 里 `filter/map` 大数组
- [ ] 高频数据批量刷新（≥30 Hz 合并），不是逐条触发
- [ ] 页面切换后无对象泄漏（QML Profiler / GammaRay 查看）
- [ ] 图片尺寸与显示尺寸匹配
- [ ] 首屏加载 < 2 s（PC）/ < 5 s（ARM）
- [ ] 空闲 CPU 接近 0（没有无意义的重绘/定时器）

### 7.3 测试策略

| 层 | 工具 | 测什么 |
|---|---|---|
| 协议/领域 | Qt Test | 拆帧、CRC、重连策略、状态机（纯 C++，最快） |
| ViewModel | Qt Test | 模型增删改、角色、代理过滤 |
| QML | Qt Quick Test | 组件行为、页面导航、绑定 |
| 端到端 | 手动脚本 + 模拟器 | 连接、采集、告警、升级全流程 |

原则：**能在 C++ 测的，不要放到 QML 测**。

---

## 8. 学习资源清单（文档 / 书 / 视频 / 社区）

### 8.1 官方文档（按学习顺序，标 ★ 为必读）

| 顺序 | 文档 | 链接 | 对应周 |
|---|---|---|---|
| 1 ★ | QML 应用总览 | https://doc.qt.io/qt-6/qmlapplications.html | 1 |
| 2 ★ | First Steps with QML | https://doc.qt.io/qt-6/qmlfirststeps.html | 1 |
| 3 ★ | 属性绑定 | https://doc.qt.io/qt-6/qtqml-syntax-propertybinding.html | 1 |
| 4 ★ | QML 编码规范 | https://doc.qt.io/qt-6/qml-codingconventions.html | 1 |
| 5 | Anchors 布局 | https://doc.qt.io/qt-6/qtquick-positioning-anchors.html | 2 |
| 6 ★ | Qt Quick Layouts | https://doc.qt.io/qt-6/qtquicklayouts-index.html | 2 |
| 7 ★ | Controls 定制 | https://doc.qt.io/qt-6/qtquickcontrols2-customize.html | 3 |
| 8 | Controls 样式 | https://doc.qt.io/qt-6/qtquickcontrols2-styles.html | 3 |
| 9 ★ | Model/View 编程 | https://doc.qt.io/qt-6/qtquick-modelviewsdata-modelview.html | 4 |
| 10 ★ | C++ 模型 | https://doc.qt.io/qt-6/qtquick-modelviewsdata-cppmodels.html | 5 |
| 11 ★ | C++ 定义 QML 类型 | https://doc.qt.io/qt-6/qtqml-cppintegration-definetypes.html | 5 |
| 12 ★ | C++ 与 QML 数据交互 | https://doc.qt.io/qt-6/qtqml-cppintegration-data.html | 5 |
| 13 | 从 C++ 操作 QML | https://doc.qt.io/qt-6/qtqml-cppintegration-interactqmlfromcpp.html | 5 |
| 14 | Context Property 的坑 | https://doc.qt.io/qt-6/qtqml-cppintegration-contextproperties.html | 5 |
| 15 ★ | qt_add_qml_module | https://doc.qt.io/qt-6/qt-add-qml-module.html | 5 |
| 16 ★ | Best Practices | https://doc.qt.io/qt-6/qtquick-bestpractices.html | 6 |
| 17 ★ | 性能注意事项 | https://doc.qt.io/qt-6/qtquick-performance.html | 9 |
| 18 | Qt SerialPort | https://doc.qt.io/qt-6/qtserialport-index.html | 7 |
| 19 | Qt Network | https://doc.qt.io/qt-6/qtnetwork-index.html | 8 |
| 20 | Qt Graphs | https://doc.qt.io/qt-6/qtgraphs-index.html | 9 |
| 21 | Qt Charts | https://doc.qt.io/qt-6/qtcharts-index.html | 9 |
| 22 | Qt SQL | https://doc.qt.io/qt-6/qtsql-index.html | 10 |
| 23 | Qt SerialBus | https://doc.qt.io/qt-6/qtserialbus-index.html | 11 |
| 24 | Qt Quick Test | https://doc.qt.io/qt-6/qtquicktest-index.html | 13 |
| 25 ★ | Embedded Linux | https://doc.qt.io/qt-6/embedded-linux.html | 14 |
| 26 | Boot to Qt | https://doc.qt.io/Boot2Qt/ | 14 |
| 27 ★ | Configure a Linux Device（交叉编译 sysroot/toolchain 写法） | https://doc.qt.io/qt-6/configure-linux-device.html | 14 |
| 28 ★ | Qt Deployment | https://doc.qt.io/qt-6/linux-deployment.html | 15 |
| 29 | Qt Creator 手册 | https://doc.qt.io/qtcreator/ | 全程 |
| 30 | QML Profiler | https://doc.qt.io/qtcreator/creator-qml-performance-monitor.html | 9、13 |
| 31 | Qt Design Studio | https://doc.qt.io/qtdesignstudio/ | 10 周后 |
| 32 | Qt SCXML 状态机 | https://doc.qt.io/qt-6/qtscxml-index.html | 8 |

### 8.2 电子书

| 书 | 说明 | 链接 |
|---|---|---|
| **The Qt 6 Book（官方 QML 书，免费）** | 最系统、与 Qt 6 同步；第 1~9 章按顺序读，10 章后按需 | https://www.qt.io/product/qt6/qml-book |
| 同上 PDF 版 | 适合离线/平板阅读 | https://qt.io/hubfs/_website/QML%20Book/qt6book-with-frontpage.pdf |
| **QML Book（Qt 5 版，免费在线）** | 内容与 Qt 6 版高度重合，示例更老但概念仍准确，可当第二遍复习 | https://qmlbook.github.io/ |
| 《Qt Quick 核心编程》（仇国平） | 中文，Qt 5 时代，绑定/模型/动画/Canvas 章节仍有价值；Qt 6 差异以官方文档为准 | 豆瓣搜索：https://search.douban.com/book/subject_search?search_text=Qt+Quick+核心编程 |
| 《Qt Creator 快速入门》（霍亚飞） | 中文，偏 Widgets/Qt 基础；QML 部分可翻阅，不建议作为主线 | 豆瓣搜索：https://search.douban.com/book/subject_search?search_text=Qt+Creator+快速入门 |
| Mastering Qt 5（Packt） | 有完整 QML 项目章节（聊天/图表），英文，版本较老，选读 | 出版社/亚马逊搜索书名即可 |

> 读书策略：**不要通读**。每周带着项目问题去读对应章节，读完立刻写代码验证。Qt 6 Book 的示例代码在 GitHub `qmlbook/qt6book`，可对照。

### 8.3 视频课程

| 资源 | 语言 | 说明 | 链接 |
|---|---|---|---|
| **Qt 官方 YouTube** | 英文 | Qt Quick/QML 教程、Qt World Summit 演讲、版本新特性 | https://www.youtube.com/@QtStudios |
| **Qt Academy（官方免费课程）** | 英文 | 体系化短课，含 QML/Quick 入门与 Qt for Device Creation 相关内容 | https://academy.qt.io/ |
| **VoidRealms（Bryan Cairns）** | 英文 | 经典 Qt/QML 系列，代码演示细，适合破冰；版本偏 Qt 5/6 早期 | https://www.youtube.com/user/VoidRealms |
| **KDAB** | 英文 | 深度技术演讲：QML 性能、Scene Graph、调试、最佳实践 | https://www.youtube.com/@KDAB |
| Udemy：Qt Quick / QML 入门课 | 英文 | 结构化课程，常有折扣；搜索 "Qt Quick and QML" | https://www.udemy.com/courses/search/?q=qt%20quick%20qml |
| B 站（中文） | 中文 | 搜「Qt6 QML」「Qt Quick 教程」，选播放量高、有配套代码的系列 | https://search.bilibili.com/all?keyword=Qt6%20QML |
| B 站（中文，串口/上位机实战） | 中文 | 搜「Qt 串口助手」「Qt 上位机」，重点看工程结构而非照抄 | https://search.bilibili.com/all?keyword=Qt%20%E4%B8%B2%E5%8F%A3%E4%B8%8A%E4%BD%8D%E6%9C%BA |

### 8.4 社区与排错

- Qt 官方论坛：https://forum.qt.io/
- Stack Overflow `qml` / `qtquick2` 标签
- Qt Bug Tracker：https://bugreports.qt.io/
- Qt 中文官网：https://www.qt.io/zh-cn
- KDE/Qt 源码：读 `qtdeclarative` 源码是进阶必经之路（第 13 周后）

### 8.5 本机示例（最高优先级，免费且与版本一致）

```text
D:/Qt/Examples/Qt-6.12.1/quick/           # QML 基础：animation、canvas、models、views、layouts、tableview、shadereffects
D:/Qt/Examples/Qt-6.12.1/quickcontrols/   # Controls 使用与定制
D:/Qt/Examples/Qt-6.12.1/demos/           # coffee、thermostat、stocqt、clocks 等完整应用
D:/Qt/Examples/Qt-6.12.1/serialport/      # 串口
D:/Qt/Examples/Qt-6.12.1/network/         # 网络
D:/Qt/Examples/Qt-6.12.1/charts/          # 图表
D:/Qt/Examples/Qt-6.12.1/graphs/          # 新图表模块
D:/Qt/Examples/Qt-6.12.1/serialbus/       # Modbus/CAN
```

建议：每周至少精读 1 个示例，按「运行 → 改一个功能 → 用进自己项目」三步走。

### 8.6 RK3588 与板端资料

| 资料 | 说明 | 链接 / 位置 |
|---|---|---|
| ★ 厂商 Linux 使用指导（本地 PDF） | SDK 编译、屏幕/DTS、烧写、uboot/内核、SD 卡升级，**板级细节以此为准** | `reference/RK3588-Linux使用指导文档.pdf` |
| Rockchip 开源仓库 | kernel / uboot / buildroot / 工具链 | https://github.com/rockchip-linux |
| Rockchip 官方 Wiki | 芯片/板级文档索引 | https://opensource.rock-chips.com/wiki_Main_Page |
| Radxa Rock 5B 文档 | RK3588 通用参考：镜像、串口、GPIO、显示、NPU | https://docs.radxa.com/en/rock5/rock5b |
| 天启/萤火虫 Wiki | 国产 RK3588 板卡资料，DTS 与屏幕配置可对照 | https://wiki.t-firefly.com/ |
| RKNN Toolkit2 | 后续想做 NPU 推理时用 | https://github.com/airockchip/rknn-toolkit2 |
| Qt Configure a Linux Device | sysroot / toolchain file 写法 | https://doc.qt.io/qt-6/configure-linux-device.html |
| Qt Embedded Linux | EGLFS / linuxfb / 输入设备 / 图形栈要求 | https://doc.qt.io/qt-6/embedded-linux.html |

> 提醒：厂商 SDK 里的 Qt 版本通常偏旧（Qt 5.x 或 6.4/6.5）。要么按本方案自己编 Qt 6.12.1，要么先明确「板端就用厂商 Qt 版本」，两套方案不要混着来。

---

## 9. 每周执行模板与复盘方法

### 9.1 一周节奏

| 时间 | 内容 |
|---|---|
| 周一 30 min | 读本周目标与验收标准，列 3 个具体问题 |
| 周二~周三 2 h | 读官方文档对应章节 + 跑示例 |
| 周四~周六 5 h | 写项目，遇到问题先查文档再搜索 |
| 周日 1 h | 补验收、写复盘（`docs/notes/week-XX.md`）、写本周知识点/面试问答（`docs/interview/week-XX.md`）、打 tag、更新下周计划 |

### 9.2 复盘笔记模板（`docs/notes/week-XX.md`）

每周同时产出两份笔记，互相配套：

- `docs/notes/week-XX.md`：复盘笔记（做了什么 / 踩了什么坑 / 数据，模板见下）；
- `docs/interview/week-XX.md`：本周重要知识点 + 面试高频问答（结构约定见 `docs/interview/README.md`）。

```markdown
# 第 XX 周：主题

## 本周目标
- [ ] ...

## 做了什么
- 项目路径：
- 关键文件：

## 三个新认知
1.
2.
3.

## 踩坑记录
| 现象 | 原因 | 解决 | 最小复现 |
|---|---|---|---|

## 性能/质量数据
- 启动：
- 帧率：
- 内存：
- 测试：

## 下周要补的债
-
```

### 9.3 里程碑与交付物

| 时间 | 交付物 | 检查 |
|---|---|---|
| 第 3 周末 | 组件库 + 主题 | 能独立复用到新工程 |
| 第 6 周末 | 可运行的设备管理壳（模拟数据） | QML 零业务逻辑 |
| 第 9 周末 | 串口 + 网络 + 曲线三个可演示 demo | 有模拟器、有性能数据 |
| 第 11 周末 | 1 kHz 采集管线跑通 | 内存/帧率达标 |
| 第 13 周末 | DeviceConsole M2 | 全流程演示脚本 |
| 第 14 周末 | RK3588 启动 + 屏幕点亮 + Qt 交叉编译完成 | bring-up 记录 + HelloRK3588 全屏运行 |
| 第 15 周末 | DeviceConsole 在板上接设备跑通 | 串口/网口/触摸/曲线可用，24 h 稳定 |
| 第 16 周末 | 产品化验收 | 部署手册 + 72 h 拷机报告 + 演示视频 + 许可清单 |

**用 git 记录学习轨迹**：每个项目一个目录，完成后 `git tag pX-done`。半年后回看，比任何笔记都值钱。

---

## 10. 常见问题 FAQ

**Q1：我 C++ 很熟，能不能跳过前 3 周直接做串口助手？**
不建议。串口助手的难点恰恰在 QML 的列表性能、绑定和线程边界。前 3 周花 20 小时，后面能省 50 小时。

**Q2：QML 里能不能写复杂逻辑？**
语法上能，工程上不该。判断标准：需要单测、需要复用、涉及协议/线程/存储 → C++。

**Q3：到底用 Qt Charts 还是 Qt Graphs？**
先看许可（Qt Charts 是 GPLv3/商业），再看需求。2D 实时曲线两者都能做；Qt Graphs 更新、3D 能力更强，但 API 仍在演进。学习阶段两个都试一遍，选型时以许可和稳定性为准。

**Q4：为什么我的 ListView 很卡？**
按顺序排查：delegate 是否太复杂 → 是否用了 `model.xxx` 动态查找 → 是否在 delegate 里做字符串/函数计算 → 数据是否逐条刷新 → `cacheBuffer` 是否过大 → 是否开了软件渲染。

**Q5：QML 和 C++ 之间传结构体很麻烦？**
用 `Q_GADGET` + `QVariantMap`，或把对象注册为 `QML_ELEMENT` 的 `QObject`。列表场景优先 `QAbstractListModel` + roles，不要传大 `QVariantList`。

**Q6：需要学 JavaScript 吗？**
只需基础（函数、数组方法、JSON）。别在 QML 里写大型 JS 逻辑。

**Q7：Qt Design Studio 要不要学？**
界面复杂度高、有设计师协作时值得学。学习阶段先用纯 QML，避免被可视化工具掩盖机制。

**Q8：嵌入式没有 GPU 能做 QML 吗？**
能，`QT_QUICK_BACKEND=software`，但复杂动画和大列表会吃力。选型时先做目标板性能验证。

**Q9：交叉编译总是缺 QML 模块？**
检查 `qt_add_qml_module` 是否包含全部 QML 文件、部署目录是否带上 `qml/` 模块、`QQmlEngine::importPathList` 是否正确。

**Q10：怎么判断自己学会了？**
能不看教程从零写出「串口 + 曲线 + 配置持久化」的小上位机，并解释每一层的职责，就算过关。

**Q11：RK3588 板端用厂商自带的 Qt，还是自己交叉编译 6.12.1？**
先看厂商 SDK 里 Qt 的版本和许可。能用（版本 ≥ 6.8、ABI 对得上、模块齐全）就先跑通 UI，把精力放在板级和业务上；要长期维护、要用新特性，就自己编 6.12.1 并装到 sysroot。**不要两套混用**——一边 apt 装的 Qt、一边自己编的 Qt，`libQt6Core` 版本冲突非常难查。

**Q12：SDK 编译报内存不足 / 编了几个小时失败？**
先看机器的 swap 和并行度（`./build.sh` 的 `-j` 参数别超过物理核数）。实在不行只编需要的目标：`./build.sh kernel`、`./build.sh uboot`，别每次全量。交叉编译 Qt 同理，先 `-skip` 掉不用的模块。

**Q13：板子上电没反应，从哪查？**
顺序：电源指示灯 → 调试串口有没有打印（没有就是 uboot/loader 问题，重新烧写）→ 有打印但卡住（看卡在哪一步，多半是 DTS/文件系统）→ 进系统后黑屏（查 `QT_QPA_PLATFORM`、DTS 屏幕节点、背光）。**先接调试串口，再动别的**。

---

## 11. 通勤碎片时间学习（手机端）

> 地铁上的目标不是「学会写代码」，而是**先把概念装进脑子、把问题攒下来**。写代码、调界面留给电脑前的时间。

### 11.1 三条原则

1. **只看本周项目要用的概念**。带着第 3 章表格里「本周关键 API」去读，读完能对上号就够，不要从头通读。
2. **视频只用来破冰**，单次不超过 15 分钟。看完整系列视频的性价比很低，QML 的手感只能在键盘上长出来。
3. **每趟留 3 分钟输出**。用自己的话记 3 条 + 1 个没想通的问题，回家直接变成当天的第一个待办。

### 11.2 手机友好的资料

| 资料 | 手机上的体验 | 怎么用 |
|---|---|---|
| [**The Qt 6 Book（PDF）**](https://qt.io/hubfs/_website/QML%20Book/qt6book-with-frontpage.pdf) | ★★★★★ 单文件、可离线、排版稳定，手机阅读器可高亮 | 通勤主力。第 1~9 章打基础，第 13/14/17 章配合通信、存储、C++ 集成按需读 |
| [Qt 6 Book 在线版](https://www.qt.io/product/qt6/qml-book) | ★★★★ 需联网，代码块可横向滑动 | 在家用电脑读，手机只做复习 |
| [官方文档（固定 6.12 版本）](https://doc.qt.io/qt-6.12/) | ★★★★ 响应式排版，单页信息密度高 | **收藏这个带版本号的地址**。别收藏 `doc.qt.io/qt-6/`，它永远指向最新版，半年后内容会变 |
| [Qt Academy](https://academy.qt.io/) | ★★★★ 短课、可分节看 | 每节 10 分钟左右的入门课最适合通勤 |
| [B 站（搜「Qt6 QML」）](https://search.bilibili.com/all?keyword=Qt6%20QML) | ★★★★★ 可缓存离线、可后台听 | 在家用 Wi-Fi 缓存，地铁上戴耳机看；优先选有配套代码的系列 |
| [Qt 官方 YouTube](https://www.youtube.com/@QtStudios) | ★★★★ 可离线下载（需 Premium） | Qt World Summit 的演讲适合「只听不看」，通勤听正好 |
| [KDAB](https://www.youtube.com/@KDAB) | ★★★ 内容偏深 | 第 5 周后再看，讲性能/Scene Graph 的很值 |
| [VoidRealms](https://www.youtube.com/user/VoidRealms) | ★★★ 版本偏旧 | 只用来破冰看「QML 长什么样」，别当规范 |
| [QML Book（Qt 5 版）](https://qmlbook.github.io/) | ★★★★ 免费在线 | 当第二遍复习，概念仍然准确 |
| 本机离线文档 `D:/Qt/Docs/Qt-6.12.1/` | — 适合平板/笔记本 | Qt Creator → Help 模式可离线全文搜索；手机上不实用，但出差带平板时很香 |

> 中文资料：《Qt Quick 核心编程》（仇国平）只适合借阅翻章节，不用买新版；中文视频在 B 站按「播放量 + 是否有配套代码」两条标准筛，比看发布时间更靠谱。

### 11.3 一趟 30 分钟怎么排

| 时段 | 做什么 | 目的 |
|---|---|---|
| 0~10 min | 读一个小节（官方文档一页，或 Qt 6 Book 半章） | 建立概念，不求记住细节 |
| 10~22 min | 看一段已缓存的视频 | 看别人怎么敲、怎么排错 |
| 22~28 min | 手机笔记写：3 条新认知 + 1 个问题 | 把「看过」变成「想过」 |
| 28~30 min | 合上手机，小声复述一遍刚才那 3 条 | 费曼技巧，检验是否真懂 |

### 11.4 按阶段的通勤内容

| 阶段 | 通勤看什么 | 别看什么 |
|---|---|---|
| A（第 1~3 周） | Qt 6 Book 第 2~6 章（Getting Started / Creator / Quick Starter / Fluid Elements / Controls）、官方 First Steps 与 Binding 两页 | 性能优化、Scene Graph 源码 |
| B（第 4~6 周） | Qt 6 Book 第 7 章（Model View）+ 第 17 章（Qt and C++，重点 Models in C++）、官方 C++ Models 与类型注册 | 通信协议细节 |
| C（第 7~11 周） | Qt 6 Book 第 13 章（Networking）、第 14 章（Storage）；各模块 index 页通读一遍，建立「有什么能力」的地图 | 逐行读示例代码（屏幕太小，效率低） |
| D（第 12~16 周） | 厂商 PDF 的章节标题与流程图、Qt Embedded Linux / Deployment 概览 | SDK 编译步骤——这类内容必须边看边敲，通勤看等于白看 |

### 11.5 不要在手机上做的事

- **不要抄代码**。小屏看长代码容易漏行，抄错一个括号要 debug 半小时。
- **不要指望手机跑 QML**。目前没有可靠的手机端 QML 运行时，别在这上面浪费时间。
- **不要通勤读 SDK / 交叉编译长文**。这类内容需要「看一步、敲一步、验证一步」，在电脑前读效率高 10 倍。
- **不要囤资料**。收藏 50 个链接不如读完 1 篇；每周只挑 1 篇精读 + 1 段视频。

### 11.6 工具建议

- **PDF 阅读器**（ReadEra / Librera / 静读天下）：支持高亮和笔记导出，读完把摘录粘进 `docs/notes/week-XX.md`。
- **视频提前缓存**：B 站 App 缓存，或 YouTube 离线下载（需 Premium），地铁没信号也能看。
- **笔记统一 Markdown**：手机端用任意支持 Markdown 的笔记 App，回家直接复制进仓库，避免格式二次转换。
- **语音备忘录**：想到一句话就录 10 秒，回家转成文字当复盘素材——比在地铁上打字快得多。
- **把本文件转成 PDF 带在身边**：浏览器打开 HTML 版 → 打印 → 另存为 PDF，手机上随时翻，不依赖网络。

---

## 附录 A. 术语表

| 术语 | 含义 |
|---|---|
| QML | Qt Meta Language，声明式 UI 语言 |
| Qt Quick | 基于 QML 的 UI 技术栈（场景图渲染） |
| Scene Graph | Qt Quick 的渲染树，独立于 QML 对象树 |
| Binding | 属性之间的自动依赖更新 |
| Delegate | 列表中每一项的模板组件 |
| Role | C++ 模型中供 QML 访问的字段名 |
| Context Property | 注入到 QML 上下文的全局对象（慎用） |
| Singleton | 全局唯一实例（QML 或 C++） |
| EGLFS | 无桌面环境的 EGL 全屏平台插件 |
| Boot to Qt | Qt 官方嵌入式发行版/工具链 |
| Backpressure | 生产快于消费时的限流策略 |
| Sysroot | 目标板根文件系统的精简副本，交叉编译时用来找头文件/库 |
| Toolchain file | CMake 交叉编译配置（编译器、sysroot、查找规则） |
| DTS/DTB | 设备树源码/二进制，描述板级硬件（屏幕、串口、GPIO） |
| libmali | ARM Mali GPU 的厂商用户态驱动（RK3588 为 Mali-G610） |
| RKDevTool | Rockchip 的镜像烧写工具（配套 DriverAssitant） |
| 只读 rootfs | 根文件系统只读挂载，防止掉电损坏系统 |

---

## 附录 B. 常用命令速查

```bash
# 运行单个 QML 文件（快速验证）
D:/Qt/6.12.1/llvm-mingw_64/bin/qml.exe Main.qml

# 静态检查（也可以直接用构建生成的 <target>_qmllint 目标）
D:/Qt/6.12.1/llvm-mingw_64/bin/qmllint.exe qml/Main.qml qml/components/*.qml

# 格式化
D:/Qt/6.12.1/llvm-mingw_64/bin/qmlformat.exe -i qml/Main.qml

# 构建（推荐：项目根有 CMakePresets.json，按操作系统自动选 preset）
cmake --preset windows           # Ubuntu: cmake --preset linux
cmake --build --preset windows   # Ubuntu: --preset linux
# Windows 上 cmake 不在 PATH 时，把 cmake 换成 D:/Qt/Tools/CMake_64/bin/cmake.exe

# Windows 部署
D:/Qt/6.12.1/llvm-mingw_64/bin/windeployqt.exe --qmldir qml build/DeviceConsole.exe

# 翻译
D:/Qt/6.12.1/llvm-mingw_64/bin/lupdate.exe qml/ -ts i18n/zh_CN.ts
D:/Qt/6.12.1/llvm-mingw_64/bin/lrelease.exe i18n/zh_CN.ts

# 调试环境变量
export QSG_INFO=1
export QT_LOGGING_RULES=qt.qml.binding.removal.info=true
export QML_IMPORT_TRACE=1
```

**RK3588 板端速查**

```bash
# 系统与硬件
uname -a; cat /etc/os-release; ldd --version | head -1        # 内核/发行版/glibc
cat /proc/device-tree/model                                    # 板型
cat /proc/cmdline                                              # 启动参数（看 console= 波特率）
ls /dev/ttyS* /dev/ttyUSB* /dev/ttyACM*                        # 串口设备
ls /dev/dri /dev/fb*                                           # 显示设备
cat /sys/class/thermal/thermal_zone*/temp                     # 温度（毫摄氏度）

# Qt 运行
export QT_QPA_PLATFORM=eglfs          # 或 wayland / linuxfb
export QT_QPA_EGLFS_KMS_CONFIG=/etc/qt/kms.json
export QSG_INFO=1
export QT_LOGGING_RULES="qt.qpa.*=true"
./DeviceConsole

# 查缺库
ldd ./DeviceConsole | grep "not found"

# 部署（主机执行）
rsync -avz --delete build-rk/ root@192.168.1.100:/opt/deviceconsole/

# 服务与日志
systemctl status deviceconsole
journalctl -u deviceconsole -f --no-pager
sudo systemctl restart deviceconsole

# 字体
fc-list :lang=zh | head
fc-cache -fv

# 串口权限
sudo usermod -aG dialout $USER
```

---

## 附录 C. 阶段自测题

**阶段 A（第 3 周末）**

1. 解释 `width: parent.width` 之后执行 `width = 100` 会发生什么，为什么。
2. `anchors` 和 `Layout` 各适合什么场景？混用会出什么问题？
3. 如何让一个组件对外只暴露“读”能力，同时内部可写？

**阶段 B（第 6 周末）**

4. `QAbstractListModel` 插入一行需要发哪些通知？顺序错了会怎样？
5. 为什么 `setContextProperty` 不推荐？替代方案是什么？
6. QML 里如何做到“搜索 10 万条数据不卡”？

**阶段 C（第 11 周末）**

7. 串口粘包/半包的本质原因是什么？你的拆帧状态机怎么处理噪声？
8. 1 kHz 数据如何做到 UI 不卡且不丢关键数据？背压丢哪类数据？
9. TCP 断线重连为什么要退避？如何避免请求超时泄漏？

**阶段 D（第 16 周末）**

10. 交叉编译后界面能开但中文变方块，排查顺序是什么？
11. EGLFS 与 Wayland 各适合什么产品形态？RK3588 上如何判断该用哪个？
12. LGPL 动态链接对闭源产品的实际义务是什么？
13. 板子插上电屏幕全黑，但 SSH 能登录、进程也在跑——按什么顺序定位？
14. 为什么 sysroot 必须来自板子自己的 rootfs？不用会出什么错？
15. 断电重启后应用没起来，systemd 和看门狗各应该怎么配、怎么查日志？

---

> **最后一句**：这套方案的重点不是“学完 QML 语法”，而是建立「QML 表达 + C++ 能力」的工程直觉。前 3 周慢一点没关系，第 5 周的 C++/QML 边界和第 7 周的串口项目是分水岭——把这两个做扎实，后面的嵌入式项目基本就是重复组合。
