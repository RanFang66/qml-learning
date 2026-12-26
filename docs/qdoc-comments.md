# QML 的 QDoc 标准注释风格

> 本文档整理 Qt 官方 QDoc 对 QML 类型（`.qml` 文件）的文档注释规范，用于给自定义组件写结构化 API 文档。
> 项目内的落地示例见 `projects/03-components/qml/` 下 9 个组件的顶部注释。
> 基准版本：Qt 6.12.1。

## 1. 基本概念

QDoc 是 Qt 官方文档生成器。QML 组件（`.qml` 文件）顶部用**文档注释块**描述类型和成员，QDoc 能据此生成 HTML 文档，qmlls 和读代码的人也能拿到结构化的 API 说明。

核心规则只有两条：

1. **用 `/*!` 开头**（感叹号），而不是普通 `/*`。`/*!` 表示「这是要生成文档的注释」，普通 `/* ... */` 不会进文档。
2. **注释块紧跟声明**。类型级注释块放在类型声明（如 `Button {`）之前；如果采用分散写法，成员注释块放在成员声明（`property ...` / `signal ...` / `function ...`）之前。

```qml
import QtQuick

/*!
    \qmltype MyButton
    \inqmlmodule MyModule
    \brief A themed button.
*/
Button {
    // ...
}
```

## 2. 类型级主题命令

放在类型注释块里，用于声明类型的元信息：

| 命令 | 作用 | 示例 |
|---|---|---|
| `\qmltype 名字` | 声明 QML 类型文档（必须） | `\qmltype AppButton` |
| `\inqmlmodule 模块` | 所属 QML 模块（URI） | `\inqmlmodule ComponentGallery` |
| `\inherits 基类` | 继承关系 | `\inherits Button` |
| `\nativetype C++类` | C++ 实现类；**`.qml` 文件类型不需要** | `\nativetype QQuickTextEdit` |
| `\brief` | 一句话简介，动词开头 | `\brief A button themed by the theme.` |
| `\since 版本` | 引入版本 | `\since 6.10` |
| `\ingroup 组名` | 归入某个文档分组 | `\ingroup qtquick-visual` |

要点：

- `\brief` 不必是完整句，常用动词开头：**Provides / Specifies / Describes / Animates / Returns**。QDoc 会把 `\brief` 拼进类型列表和表格里。
- `\nativetype` 只用于「C++ 类暴露为 QML 类型」的情况；本项目组件都是纯 `.qml` 文件，不写。
- `\inherits` 只在根不是默认 `Item` 时更有意义（如继承 `Button`、`Dialog`、`Shape`）。

## 3. 成员命令

### 3.1 属性：`\qmlproperty`

```
\qmlproperty <类型> <类型名>::<属性名>
```

命令后跟一段说明。两种放置方式 QDoc 都认：

- **集中式**：所有 `\qmlproperty` 列在类型注释块里（本项目采用）。
- **分散式**：每个 `\qmlproperty` 注释块紧跟对应的 `property` 声明（Qt 自带 `SignalSpy.qml` 采用）。

```qml
/*!
    \qmltype LabeledField
    \inqmlmodule ComponentGallery
    \brief A text field with a label, placeholder and optional error text.

    \qmlproperty string LabeledField::label
    This property holds the field label. It is a required property.

    \qmlproperty string LabeledField::text
    This property holds the text entered in the field. It is an alias to the
    internal \l TextField's \c text property.

    \qmlproperty bool LabeledField::echoModePassword
    This property holds whether the field masks input as a password.
*/
```

### 3.2 信号：`\qmlsignal`

```
\qmlsignal <类型名>::<信号名>(<参数>)
```

信号文档**必须写三件事**（Qt 官方要求）：触发条件、对应的 handler、是否带参数。

```qml
/*!
    \qmlsignal ConfirmDialog::confirmed()
    This signal is emitted when the user clicks the confirm button, before the
    dialog closes. The corresponding handler is \c onConfirmed.
*/

/*!
    \qmlsignal SegmentedControl::selected(int index)
    This signal is emitted when the user selects the option at \a index. The
    corresponding handler is \c onSelected.
*/
```

### 3.3 方法 / 函数：`\qmlmethod`

```
\qmlmethod <返回类型> <类型名>::<方法名>(<参数>)
```

方法文档动词开头（Returns / Clears / Deletes / Copies / Queues），并写清参数（用 `\a`）和返回值。

```qml
/*!
    \qmlmethod void Toast::show(string message, string level)
    Queues \a message at the given \a level and starts showing the queue if it
    is idle. The default level is \c "info".
*/
```

## 4. 段落内联标记

| 标记 | 作用 | 示例 |
|---|---|---|
| `\c` | 行内代码字体 | `\c "primary"`、`\c hoverEnabled` |
| `\a` | 参数引用（斜体） | `\a message`、`\a index` |
| `\l` | 链接到其他类型/属性 | `\l Button`、`\l Theme`、`\l TextField` |
| `\sa` | 「See also」引用，逗号分隔 | `\sa IconButton, Theme` |
| `\note` | 提示框 | `\note This is experimental.` |
| `\warning` | 警告框 | `\warning Do not use in production.` |
| `\code ... \endcode` | 代码块 | 任意代码 |
| `\qml ... \endqml` | QML 代码块（带高亮） | QML 代码 |
| `\section1 / \section2` | 分节标题 | `\section2 Example Usage` |
| `\readonly` | 标记只读属性 | `\readonly` |

## 5. 官方写作句式规范

来自 Qt QDoc 手册（`qtwritingstyle-qml.html`）：

### 5.1 属性文档常用开头

| 句式 | 适用 |
|---|---|
| `This property holds ...` | 描述属性含义（最常用） |
| `This property describes ...` | 描述行为/语义 |
| `This property represents ...` | 抽象/表示关系 |
| `Returns true when ... and false when ...` | **只读**布尔属性 |
| `Sets the ...` | 配置型属性 |

### 5.2 信号文档

- 说明触发条件：`This signal is emitted when ...` / `Triggered when ...` / `Emitted when ...`；
- 提到对应 handler：`The corresponding handler is \c onXxx.`；
- 说明是否带参数、参数含义。

### 5.3 方法文档

动词开头，并覆盖：返回值类型、每个参数（`\a`）、函数做了什么。

- `Returns ...`（访问器）
- `Copies ...`（构造）
- `Destroys ...`（析构）
- `Clears ...` / `Deletes ...` / `Queues ...`（动作）

## 6. 完整示例

一个组件注释的完整参考（来自本项目 `AppButton.qml`）：

```qml
/*!
    \qmltype AppButton
    \inqmlmodule ComponentGallery
    \inherits Button
    \brief A button themed by the application theme.

    AppButton is a \l Button with application-themed colors and several style
    variants. Its colors react to the button state: disabled, pressed,
    checked, hovered (requires \c hoverEnabled), and keyboard focus
    (\c visualFocus).

    \qmlproperty string AppButton::label
    This property holds the text displayed on the button. It is a required
    property.

    \qmlproperty string AppButton::variant
    This property holds the style variant of the button. One of
    \c "primary", \c "secondary", \c "danger", or \c "ghost". The default is
    \c "primary".

    \sa IconButton, ConfirmDialog, Theme
*/
Button {
    // ...
}
```

信号 / 方法完整的例子（`ConfirmDialog.qml`、`Toast.qml`）：

```qml
/*!
    \qmlsignal ConfirmDialog::confirmed()
    This signal is emitted when the user clicks the confirm button, before the
    dialog closes. The corresponding handler is \c onConfirmed.
*/

/*!
    \qmlmethod void Toast::show(string message, string level)
    Queues \a message at the given \a level and starts showing the queue if it
    is idle. The default level is \c "info".
*/
```

## 7. 本项目落地情况

`projects/03-components/qml/` 下 9 个组件（`AppButton`、`IconButton`、`StatusLed`、`LabeledField`、`Card`、`SectionHeader`、`ConfirmDialog`、`Toast`、`SegmentedControl`）的顶部注释均已按本规范写成：

- 类型级：`\qmltype` + `\inqmlmodule` +（`\inherits`）+ `\brief` + 详细描述；
- 成员：`\qmlproperty` / `\qmlsignal` / `\qmlmethod`，说明以 `This property holds ...` / `This signal is emitted ...` / 动词开头；
- 结尾用 `\sa` 给出关联类型；
- 必填项在属性说明里标注 `It is a required property.`。

## 8. 如何用 QDoc 生成 HTML 文档

本节是本机 Qt 6.12.1 实测通过的最小流程（用 `projects/03-components` 的组件注释生成）。

### 8.1 工具位置

QDoc 随 Qt 安装，不需要额外安装：

```bash
/opt/Qt/6.12.1/gcc_64/bin/qdoc --version   # qdoc 6.12.1
# Windows: D:/Qt/6.12.1/llvm-mingw_64/bin/qdoc.exe
```

### 8.2 最小 `.qdocconf` 配置

在项目旁建一个配置文件（例如 `gallery.qdocconf`）：

```ini
project        = ComponentGallery
description    = Component gallery P3 components
version        = 1.0

outputdir      = doc
outputformats  = HTML
headerdirs     = src
sourcedirs     = src
exampledirs    = src
examples.fileextensions = *.qml

# 依赖 Qt 的 QML 模块，让 \inherits Button 等基类型能解析、继承成员能列出
depends        = qtquick qtqml qtquickcontrols qtcore qtgui

HTML.nosubdirs = true
```

### 8.3 运行命令

```bash
qdoc gallery.qdocconf --indexdir /opt/Qt/Docs/Qt-6.12.1
```

两个关键点（实测踩过）：

1. **`--indexdir` 是命令行参数，不是 qdocconf 变量**。它指向 Qt 文档目录，QDoc 会在其下找 `<模块>/<模块>.index` 文件（如 `qtquick/qtquick.index`）。缺了它，`depends` 会报 `Dependent modules specified, but no index directories were set`，且所有基类型链接失败。
2. **Controls 模块名是 `qtquickcontrols`，不是 `qtquickcontrols2`**（Qt 文档目录里是 `qtquickcontrols/qtquickcontrols.index`）。

### 8.4 输出结果

运行后 `doc/html/` 下每个 `\qmltype` 生成两个页面：

```
qml-appbutton.html          # 类型页：\brief + 详细描述 + \qmlproperty 说明 + \sa
qml-appbutton-members.html  # 成员页：完整成员列表（含继承自 Button 的成员）
qml-card.html / qml-card-members.html
...
```

实测效果：

- ✅ `\brief`、详细描述、`\qmlproperty` 的说明文字、`\sa`（See also）都正确渲染；
- ✅ 配好 `depends` + `--indexdir` 后，`\inherits Button` 的继承关系和「继承自 Button / AbstractButton / Control / Item 的成员」列表正常生成；
- ⚠️ 纯 `.qml` 项目（无 C++ 头文件）有两点局限，见下节。

### 8.5 已知局限与警告

对**纯 QML 项目**（组件都是 `.qml` 文件、没有 C++ 类暴露为 QML 类型），QDoc 有两个常见警告：

| 警告 | 原因 | 处理 |
|---|---|---|
| `Could not resolve QML import statement for type 'Xxx'` | QDoc 不完整解析 `.qml` 文件的 `import QtQuick` 语句，因此无法自动列出 `.qml` 里自己声明的属性（如 `label` / `variant`） | 对学习项目可忽略；要完整列出需提供 `.qmltypes` 文件（`qt_add_qml_module` 会生成）并用 `qmltypes` 变量指向它，配置较复杂 |
| `'\brief' statement does not end with a full stop` | `\brief` 句末没写句号 | 给 `\brief` 补句号（本项目的 GalleryPage、Theme 两个组件有此警告） |

结论：QDoc 能生成可读的类型页文档；成员**继承列表**完整，但 `.qml` 文件里**自己声明的属性列表**需要额外 `.qmltypes` 支持。对个人学习项目，「结构化注释 + 生成基本类型页」已经足够，不必强求零警告。

### 8.6 更省事的替代：让 IDE / qmlls 帮你读注释

QDoc 的配置和警告调优有成本。日常开发里，同样的 `\qmltype` / `\qmlproperty` 注释也直接服务于 **qmlls / Qt Creator**：悬停类型、补全属性、读代码的人都能看到结构化的 API 说明。所以「写标准注释」本身就有价值，生成 HTML 文档是可选的一步，按需跑即可。

## 9. 延伸阅读

本机 Qt 6.12.1 文档：

- `/opt/Qt/Docs/Qt-6.12.1/qdoc/qtwritingstyle-qml.html` —— QML 文档风格（类型/属性/信号/方法的写作句式，本文第 5 节来源）
- `/opt/Qt/Docs/Qt-6.12.1/qdoc/27-qdoc-commands-alphabetical.html` —— 全部 QDoc 命令索引
- `/opt/Qt/Docs/Qt-6.12.1/qdoc/qdoc-guide-writing.html` —— QDoc 写作指南
- `/opt/Qt/Docs/Qt-6.12.1/qdoc/04-qdoc-commands-textmarkup.html` —— 文本标记命令（`\c` `\a` `\l` `\note` 等）
- `/opt/Qt/Docs/Qt-6.12.1/qdoc/14-qdoc-commands-contextcommands.html` —— 主题命令（`\qmltype` `\qmlproperty` 等）

Qt 官方源码示例：

- `/opt/Qt/6.12.1/gcc_64/qml/QtTest/SignalSpy.qml` —— 分散式 `\qmlproperty` / `\qmlmethod` 写法
- `/opt/Qt/Examples/Qt-6.12.1/demos/.../ArcItem.qml` —— 集中式 `\qmltype` + 详细描述的写法
