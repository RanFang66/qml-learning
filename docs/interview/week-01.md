# 第 1 周 · 属性绑定与组件生命周期：知识点与面试高频问答

- 项目：`projects/01-bindings/`（P1 绑定实验台）
- 配套阅读：`projects/01-bindings/01-binding实现指导.html`、`02-binding自测解析.html`、`README.md`
- 复盘笔记：`docs/notes/week-01.md`（模板见 `QML学习方案.md` 9.2）
- 基准版本：Qt 6.12.1（文中「实测」均在本机 Qt 6.12.1 上跑过）

---

## 0. 知识地图

| 概念 | 一句话 | 项目里的落点 |
|---|---|---|
| 属性绑定 | 属性写成表达式，依赖变化自动重算 | `fahrenheit: celsius * 9 / 5 + 32` |
| 赋值杀绑定 | 命令式 `x.y = v` 会移除该属性上的绑定，且不会自动恢复 | BindingBreakPage 的 `width = 120` |
| `Binding` 元素 | 独立对象形式的绑定，可 `when` 开关、可配 `restoreMode` | ConverterPage 滑块 ↔ celsius；BindingBreakPage 橙色块 |
| `Qt.binding()` | 在 JS 赋值里**重建**绑定 | BindingBreakPage「恢复绑定」 |
| `readonly property` | 对外只读，内部绑定照常更新 | `fahrenheit` / `kelvin` |
| `required property` | 创建时必须赋值，漏传时 qmllint + 运行期都会报 | `Section.title`、delegate 的模型字段 |
| `Component.onCompleted` / `onDestruction` | 对象构造完成 / 开始销毁的钩子 | LifecyclePage、Loader |
| `pragma ComponentBehavior: Bound` | 组件绑定到原上下文；delegate 模型字段必须显式 `required property` | `Main.qml`、`CounterPage.qml` |
| ListModel / ListView | 数据模型 + 视图，delegate 用 `required property` 接 role | CounterPage 历史与重做栈 |
| `Gradient` / `GradientStop` | `Rectangle` 的渐变属性，stop 的颜色/位置也是绑定 | LinkagePage 色块（改造题②） |

---

## 1. 核心知识点

### 1.1 属性绑定怎么工作

- 绑定是**声明式依赖**：`width: parent.width * 0.5` 在求值时，QML 引擎记录「读了谁的哪个属性」，并订阅该属性的变化通知。
- 依赖变化 → 该属性被标脏 → 下一轮重新求值并写回。跨 C++ 同理：依赖的是 `Q_PROPERTY` 的 `NOTIFY` 信号。
- 每个属性**至多挂一个绑定**；绑定属于该属性本身，而不是某个语句。
- 绑定循环：`width: height + 10` 与 `height: width + 10` 互相依赖，运行期报 `Binding loop detected for property "..."`。解决：拆出独立数据源、去掉环，或改成单向更新。

### 1.2 赋值 vs 绑定（本周最重要）

```qml
Rectangle {
    width: parent.width          // ① 声明绑定
    // ...
    Component.onCompleted: {
        width = 100              // ② 命令式赋值：绑定被永久移除
    }
}
```

- `width = 100` 等价于 `setProperty`：引擎把「`width` 上的绑定」摘掉再写入常量 100。`parent.width` 之后再怎么变,`width` 都不再跟——不报错、不恢复。
- 想「改值的同时保留联动」，只能**重建绑定**：

```qml
width = Qt.binding(function() { return parent.width })
```

- 更推荐**声明式**：把「是否手动覆盖」建模成一个属性，用 `manual ? 100 : parent.width` 或 `Binding { when: !manual }` 表达。
- 排查「绑定莫名其妙断了」：打开日志类别 `qt.qml.binding.removal`（官方文档写法是 `QLoggingCategory::setFilterRules("qt.qml.binding.removal.info=true")`，命令行可 `QT_LOGGING_RULES="qt.qml.binding.removal.info=true" ./BindingsLab`），引擎会打印绑定被移除的诊断信息。

### 1.3 三种「绑定」写法对比

| 写法 | 占用目标的绑定槽？ | 能开关？ | 关闭/销毁时恢复？ | 典型场景 |
|---|---|---|---|---|
| `prop: expr` | 是 | 否（要靠条件表达式） | n/a | 默认首选 |
| `Binding { target; property; value; when; restoreMode }` | 否（由 Binding 对象写入目标） | `when: bool` | 由 `restoreMode` 决定 | 双向控件、临时接管、需要在 JS 里动态开关 |
| `prop = Qt.binding(fn)` | 是（新绑定替换旧绑定） | 否 | n/a | 命令式代码里「恢复/重建绑定」 |

`Binding.restoreMode`（Qt 6.12.1 文档）：

| 值 | 含义 |
|---|---|
| `Binding.RestoreNone` | 停用/销毁时什么都不恢复，保留最后写入的值 |
| `Binding.RestoreBinding` | 原来属性有绑定 → 恢复那个旧绑定 |
| `Binding.RestoreValue` | 原来是普通值 → 恢复原值 |
| `Binding.RestoreBindingOrValue`（**默认**） | 原样恢复 |

> 官方文档备注：`restoreMode` 是为兼容旧版本保留的属性，新代码优先用条件表达式 / `when` 控制。
> `when: false` 时 Binding 不写入目标属性，重新为 `true` 后继续写。`delayed: true` 会把写入推迟到事件队列清空后（防中间值闪烁/优化性能，但会多一层代理对象开销）。

本项目用法（ConverterPage）：`Slider` 既要响应用户拖动（写回唯一数据源），又要跟随 `celsius` 的变化。直接写 `value: page.celsius` 会被 Slider 拖动时的内部赋值断掉，所以拆成两半：`onMoved: page.celsius = value` + `Binding { target: celsiusSlider; property: "value"; value: page.celsius; restoreMode: Binding.RestoreNone }`。

### 1.4 属性修饰符

| 写法 | 要点 |
|---|---|
| `property real celsius: 25` | 可读写；冒号后面是**初始绑定** |
| `readonly property real kelvin: celsius + 273.15` | 外部无法赋值，内部绑定照常更新 |
| `required property string title` | 实例化时必须传入；漏传 → `qmllint` 报 `Component is missing required property title from Section [required]`，运行期报 `Required property title was not initialized` |
| `property alias content: body.data` | 别名，不新存数据；`default property alias` 让子对象默认放进内部容器（`Section.qml`） |
| `property var` | JS 对象引用；**修改对象内部字段不会触发属性变化通知**，要整体重新赋值或用 ListModel/QObject |

### 1.5 生命周期与动态创建

- 构造：创建对象树 → 属性赋值 / 绑定求值 → 子对象创建 → 全部实例化完成后触发 `Component.onCompleted`。
- 销毁：对象开始销毁时触发 `Component.onDestruction`，用来撤销 `onCompleted` 里做的副作用。
- **顺序**：官方文档对 `completed()` 和 `destruction()` 都写明 *"The order of running the handlers is undefined"*。本项目实测（Qt 6.12.1）：同一组件树里 onCompleted 父先于子、onDestruction 子先于父，但兄弟节点之间顺序不保证（测试里出现过第二个子节点先打印）。**不要依赖钩子顺序**，需要确定顺序就用显式信号/属性依赖。
- 动态创建：
  - `Loader { active; sourceComponent; asynchronous }`：`active` 控制创建/销毁；`asynchronous: true` 在后台创建，完成前 `status == Loader.Loading`。
  - `Component.createObject(parent)` 同步创建；`incubateObject` 异步创建。
  - 动态对象最好有 parent（或自己 `destroy()`），否则生命周期交给 JS 垃圾回收，时机不确定。
- **为什么不在 `onCompleted` 里读 C++ 数据**：
  1. C++ 数据常常是异步就绪的（`engine.load()` 之后才开串口/连网/查库），`onCompleted` 时可能还是空的；
  2. 读一次不建立绑定，之后 C++ 侧更新 UI 不会变；
  3. 正确做法：C++ 用 `Q_PROPERTY(... NOTIFY xxxChanged)` 暴露，QML 直接绑定；或用 `Connections` 监听「数据就绪」信号。`onCompleted` 只做纯 UI 侧初始化（补默认值、启动动画、打日志）。

### 1.6 `pragma ComponentBehavior: Bound`

文件顶部（本项目 `Main.qml`、`CounterPage.qml`）写了：

```qml
pragma ComponentBehavior: Bound
```

官方语义（Qt 6.4 引入，默认仍是 `Unbound`，官方说未来默认将改为 `Bound`）：

1. **把文件内所有内层组件（delegate、内联 `Component`、`Component {}`）绑定到它们原本的上下文**：组件只能在这个 context 里实例化；因此外层 id 在运行时一定存在，qmllint / qmlls 可以放心假定外层 id 及其类型可用（补全、类型检查更准）。
2. **delegate 不再获得私有 context**：模型数据（role、`index`、`modelData`）**只能**通过 `required property` 显式声明才能拿到；不声明直接写 `text: delta` 运行期报 `ReferenceError: delta is not defined`，`model.xxx` 这种写法也失效。声明之后正确的代码在 `qmllint` 下是**零警告**的，拼错名会被准确标出并给出正确建议。
3. **名字冲突规则**：`Bound` 时，外层 id 优先于组件内同名属性（官方例子：`ListView { id: color; property int r: 12; delegate: Rectangle { ... color.r } }` 实测 Bound 打印 `12`，即外层 id；`Unbound` 打印 `1`，因为 `color` 命中了 `Rectangle` 自己的颜色属性）。`Unbound` 时本地属性优先。
4. 对比 `Unbound`：模型 role 通过 delegate 的私有 context 注入，不声明也能用（`text: delta` 能跑），但 `qmllint` 会一直报 `Unqualified access [unqualified]` 并给出错误建议（`Did you mean "data"`），且外层 id 在"换 context 实例化"时可能不存在，工具无法静态检查。

### 1.7 ListModel / ListView 与 undo/redo 栈

- ListModel 的 role 就是 append 对象的字段名；delegate 里 `required property int index`、`required property int delta` 等按 role 声明。
- 常用 API：`append(obj)`、`get(i)`（返回 JS 对象）、`remove(i)`、`clear()`、`count`。
- 视图靠模型的行变化信号自动更新，不需要手动刷新。
- 改造题③的撤销/重做：撤销时把 `get(idx)` 搬到 `undoHist`，重做时再搬回 `history`；**任何新操作必须 `undoHist.clear()`**（标准 undo/redo 语义），「重置」要同时清空两个栈。

### 1.8 本周顺带用到的点

- `Gradient` 是 `Rectangle` 的属性：`Gradient { orientation; GradientStop { position; color } }`；stop 的 `color` / `position` 都是绑定；设置 `gradient` 后 `color` 被忽略；`spread` 不属于 QtQuick 的 `Gradient`（那是 `QtQuick.Shapes` 的 `ShapeGradient`）。
- 颜色函数：`Qt.rgba` / `Qt.hsla`（h 取值 0~1，不是 0~360）/ `Qt.lighter` / `Qt.darker`；`Qt.hsla` 的 alpha 第 4 个参数别写错（本项目改造题②踩过 `0.1` vs `1.0`）。
- `anchors` 与 `Layout.*`：在 Layout 容器里用 `Layout.fillWidth/fillHeight`，别和 `width` 绑定混用；普通 `Item` 容器才用 `anchors.fill: parent`。

---

## 2. 面试高频问答

### Q1. `width: parent.width` 之后再 `width = 100`，为什么绑定会永久断开？怎么恢复？

**30 秒回答**：QML 每个属性至多挂一个绑定。`: ` 语法声明的是绑定；`width = 100` 是命令式赋值（等价 `setProperty`），会把 `width` 上的绑定移除并写入常量，之后 `parent.width` 变化不会再通知它，引擎也不会自动还原。恢复只能重新建立绑定：`width = Qt.binding(() => parent.width)`，或改成声明式条件表达式/`Binding` 元素。

**解析**

- 绑定不是「监听器列表」，而是属性自身的一个槽位；赋值覆盖的是槽位本身。
- 在 `Component.onCompleted` 里赋值同样会断开（看起来像初始化，本质是赋值）。
- 声明式替代：

```qml
// 方案 A：条件表达式
width: manual ? 100 : parent.width

// 方案 B：Binding 开关
Binding { target: rect; property: "width"; value: parent.width; when: !manual }
```

**追问 / 加分点**

- 怎么定位「绑定被谁删了」：开启 `qt.qml.binding.removal.info=true` 日志类别，引擎会输出诊断信息（文档明确说这只是诊断辅助，不代表一定是 bug）。
- QML 绑定对 C++ 同样有效：依赖的是 `Q_PROPERTY` 的 `NOTIFY` 信号；C++ 侧不发通知，QML 绑定就不会刷新（第 5 周 C++ 模型的核心）。

### Q2. `Binding { when; restoreMode }` 与直接赋值（或 `prop: expr`）有什么区别？

**30 秒回答**：`Binding` 是独立对象，由它把 `value` 写到 `target.property`，不占用目标属性原有的绑定槽。`when: false` 时暂停写入；停用或销毁时由 `restoreMode` 决定恢复行为：`RestoreNone` 不恢复、`RestoreBinding` 恢复原绑定、`RestoreValue` 恢复原值、`RestoreBindingOrValue`（默认）原样恢复。而直接赋值会永久移除原绑定。

**解析**

- `when: false` 只是不写，不会把目标属性设成别的值；`when` 重新为 `true` 后继续写。
- 和直接写 `prop: expr` 的区别：后者没有「开关/恢复」语义，想关只能销毁整个对象或用条件表达式。
- 官方文档注明 `restoreMode` 是为兼容旧版本保留的，新代码优先用条件表达式或 `when`；但读老代码必须认识它。
- 本项目：`ConverterPage` 的 `Binding { target: celsiusSlider; property: "value"; value: page.celsius; restoreMode: Binding.RestoreNone }` —— 拖动滑块时不会被「恢复」成过期值；`BindingBreakPage` 的橙色块用 `when` 开/关绑定，对比直接赋值断绑。

**追问 / 加分点**

- `delayed: true` 的作用：等事件队列清空再写，避免中间值闪烁；有代理对象开销。
- `Binding` 也能绑「QML 拿不到 id 的 C++ 对象属性」（`Binding { app.enteredText: ... }`），这是它存在的原始理由之一。

### Q3. `Qt.binding()` 和 `Binding` 元素有什么区别？

**30 秒回答**：`Qt.binding(fn)` 返回一个绑定对象，赋值时安装到属性上（占用绑定槽），用于在命令式代码里**重建**绑定；`Binding {}` 是声明式对象，有 `target/property/value/when/restoreMode`，可以不占用目标属性原绑定槽、可随时开关和恢复。

**解析**

```qml
// 重建绑定（BindingBreakPage「恢复绑定」）
rect.width = Qt.binding(function() { return container.width * 0.5 })

// 可开关的绑定
Binding { target: rect; property: "width"; value: container.width * 0.5; when: useBinding }
```

**追问 / 加分点**：`Qt.binding` 里用箭头函数也可以（`Qt.binding(() => ...)`）；但箭头函数里 `this` 语义和普通函数不同，QML 里多写 `function() { ... }` 更省心。

### Q4. `Component.onCompleted` 的触发时机？为什么不在里面读 C++ 数据？

**30 秒回答**：它在对象及子对象实例化完成、属性与绑定都求值之后触发，是通过 `Component` 附加类型提供给任意对象的信号。不建议在里面读 C++ 数据，因为 C++ 数据常是异步就绪的（`engine.load()` 之后才填），此时可能为空；而且只读一次不会形成绑定，之后数据变化界面不会更新。正确做法是 C++ 用 `Q_PROPERTY + NOTIFY` 暴露并用绑定，或监听就绪信号。

**解析**

- `onCompleted` 适合：纯 UI 初始化（默认值、焦点、启动动画、打日志）、纯本地逻辑。
- C++ 数据绑定示例（第 5 周后）：

```qml
Text { text: backend.temperature.toFixed(1) + " °C" }   // backend.temperature 变化 (NOTIFY) 自动刷新
```

- 如果确实要「等数据就绪」：用 `Connections { target: backend; function onReady() { ... } }`，而不是在 `onCompleted` 里轮询/假设已就绪。

**追问 / 加分点**

- `Component.onCompleted` 的 `Component` 是**附加类型**（attached type），所以任何 QML 对象都能写。
- 销毁时对应 `Component.onDestruction`，用于撤销在 completed 里做的事（如注销回调、停定时器）。

### Q5. `onCompleted` / `onDestruction` 的调用顺序？Loader 创建的子组件呢？

**30 秒回答**：官方文档明确写两者的 handler 执行顺序是 **undefined**，不要依赖。本项目实测同一组件树 onCompleted 父先于子、onDestruction 子先于父，但兄弟之间顺序不保证。Loader / `Component.createObject` 创建的是独立组件，它的 onCompleted 在创建那一刻触发（异步 Loader 则稍后，完成前 `status == Loading`），销毁跟随 `Loader.active = false` 或父对象销毁。

**解析**

- 需要确定顺序 → 用显式信号、属性绑定或对象引用，别赌钩子顺序。
- 异步创建时，页面 `onCompleted` 早于子组件的 `onCompleted` 完全正常。

### Q6. `property`、`readonly property`、`required property`、`property alias`、`default property` 的区别？

**30 秒回答**：`property` 可读可写，冒号后是初始绑定；`readonly property` 对外只读但内部仍可绑定更新；`required property` 强制实例化时赋值，漏传 qmllint 与运行期都会报错；`property alias` 是已有属性的别名；`default property` 决定未指定属性名的子对象放到哪（`Section.qml` 的 `default property alias content: body.data`）。

**追问 / 加分点**：`property var` 内部字段修改不触发通知（绑定不会重算）；要通知得整体赋值或用 `ListModel`/`QObject` 属性。`readonly` 不是常量——绑定依赖变化时它照样变。

### Q7. QML 绑定是怎么感知依赖变化的？

**30 秒回答**：求值表达式时引擎记录读过哪些对象的哪些属性，并订阅它们的变更通知；依赖变化时把绑定标脏重算。对 C++ 属性来说，通知就是 `Q_PROPERTY` 的 `NOTIFY` 信号，所以 C++ 属性没有 NOTIFY，QML 绑定就不会更新。

**追问 / 加分点**：JS 里 `var x = obj.list; x.push(1)` 对 `property var` 内部数组/对象的修改不会产生通知；应整体赋值 `obj.list = ...` 或用 `ListModel`。这也解释了为什么 `onXxxChanged` 里手工同步容易漏。

### Q8. 什么是 binding loop？如何发现与解决？

**30 秒回答**：两个以上属性通过绑定互相依赖形成环，运行期打印 `Binding loop detected for property "..."`。解决：引入独立数据源打破环；或改成单向更新/显式函数计算；避免用互相赋值来做同步。

**解析**

```qml
// 环：a 依赖 b，b 依赖 a
Rectangle { id: a; width: b.height + 10 }
Rectangle { id: b; height: a.width + 10 }
```

**加分点**：`width` 与 `height` 相互依赖是很常见的环；`anchors` 互锚也会触发。排查时看警告里的属性名和调用栈，从"谁应该持有真实数据"入手。

### Q9. 为什么不建议在 `onXxxChanged` 里手工同步？什么时候才用信号处理器？

**30 秒回答**：绑定是单向数据流、自动重算；在 `onXxxChanged` 里互相赋值会引入顺序依赖、重复计算、漏同步风险，甚至形成环。信号处理器留给**副作用和用户交互**：`onClicked`、`onMoved`、`onEditingFinished`、写日志/发请求/启动动画。不要在 handler 里给已绑定的属性赋值（会杀绑定）。

### Q10. `pragma ComponentBehavior: Bound` 是什么，解决什么问题？

**30 秒回答**：它把文件内所有内层组件（delegate、内联 `Component`）绑定到原本的上下文，并取消 delegate 的私有 context。效果是：① 外层 id 在运行时一定可用，qmllint 能按类型检查；② 模型数据（role、`index`、`modelData`）必须用 `required property` 显式声明，不声明直接写 role 名会运行期 `ReferenceError`，`model.xxx` 写法也失效；③ 名字冲突时外层 id 优先于组件内本地属性（`Unbound` 时相反）。

**解析（实测对比，Qt 6.12.1）**

- 没加 `Bound`、不声明 role：`delegate: Text { text: delta }` 能跑（打印 `1`），但 `qmllint` 报 `Unqualified access [unqualified]` 且建议改成 `data`——动态作用域下工具不知道 `delta` 是什么。
- 加了 `Bound`、不声明 role：运行期 `ReferenceError: delta is not defined`（文本为空），`qmllint` 同样报 `Unqualified access`。必须写 `required property int delta`，此时 `qmllint` 零警告，拼错（如 `delata`）时会准确建议 `delta`。
- 名字冲突（官方例子）：`ListView { id: color; property int r: 12; delegate: Rectangle { ... color.r } }` —— `Bound` 打印 `12`（外层 id），`Unbound` 打印 `1`（命中了 `Rectangle` 自己的 `color` 颜色属性）。
- 官方文档还说明：`Bound` 后组件不能在外来 context 中实例化（如 C++ `QQmlComponent::create(context)` 传入别的 context）；这正是 `Unbound` 下工具"不敢"假定外层 id 类型的原因。
- 默认行为是 `Unbound`，官方注记未来版本默认会改为 `Bound`。

本项目 `Main.qml` 的 `Repeater` delegate 里 `required property string modelData`、`CounterPage.qml` 的 ListView delegate 里 `required property int index/delta/before/after` 都是这个原因。

### Q11. ListView delegate 里为什么要写 `required property int index/delta`？模型变化视图怎么刷新？

**30 秒回答**：delegate 的上下文会提供 `index` 和模型的 role 字段，用 `required property` 声明后它们成为 delegate 自己的属性（配合 `Bound` 让作用域明确、qmllint 可检查）。模型发生增删改时 ListModel 发对应的行变化信号，ListView 增量刷新，这是模型通知驱动的，不需要手动刷新。

**加分点**：history 和 undoHist 用 `get(idx)` 拿到 JS 对象再 `append` 到另一个 ListModel 就是标准的 undo/redo 栈搬运；新操作不清空 redo 栈是经典 bug（本项目改造题③踩过并已修）。

### Q12. `anchors` 和 `width/height` 绑定能混用吗？

**30 秒回答**：同一方向上不要既用 anchors 又用 width/height 绑定，会冲突（Qt 会警告并忽略其中之一）。容器里用 `anchors.fill: parent`，`Layout`（RowLayout/ColumnLayout 等）子项用 `Layout.fillWidth/fillHeight`，且不要在 Layout 子项上再用 anchors。

### Q13. `Component.onCompleted` 为什么能写在任意对象里？什么是附加属性？

**30 秒回答**：`Component` 是附加到 QML 对象上的附加类型（attached type），`completed` / `destruction` 是它的附加信号，因此任何对象都能通过 `Component.onCompleted` 访问。附加属性/信号用 `Provider.property` 语法，常见还有 `Layout.fillWidth`（`QtQuick.Layouts` 附加到子项上）。

### Q14. （C++ 预告）把 C++ 数据暴露给 QML 并保持绑定刷新，需要什么？

**30 秒回答**：类继承 `QObject`，属性用 `Q_PROPERTY(type name READ name NOTIFY nameChanged)`，变化时发 `NOTIFY` 信号；类型注册用 `QML_ELEMENT`（推荐）或 `qmlRegisterType`；简单原型可以 `setContextProperty`，但不要堆全局对象（本项目约定不用它）。第 5 周 P5 会做 `QAbstractListModel` + `QML_ELEMENT`。

---

## 3. 自测清单（合上文档口述）

- [ ] 能画/说出 `width: parent.width` 被赋值后，依赖关系发生了什么变化；能说出两种重建绑定的写法。
- [ ] 能说出 `Binding` 的 4 种 `restoreMode` 及其默认值，能举例说明什么时候用 `RestoreNone`。
- [ ] 能说出 `Qt.binding()`、`Binding{}`、`prop: expr` 三者的适用场景。
- [ ] 能说出 `Component.onCompleted` 的触发时机，以及「不在里面读 C++ 数据」的两条理由。
- [ ] 能说出 `required property` 漏传时 qmllint 和运行期分别报什么错。
- [ ] 能解释 binding loop 的成因、报错文案和排查/解决思路。
- [ ] 能解释 `pragma ComponentBehavior: Bound` 解决了什么问题。
- [ ] 能说出 undo/redo 栈的搬运逻辑，以及「新操作为什么必须清空 redo 栈」。
- [ ] 能说出 `anchors` 与 `Layout.*` 的使用边界。

---

## 4. 延伸阅读（本机 Qt 6.12.1 文档）

`/opt/Qt/Docs/Qt-6.12.1/qtqml/`：

- `qml-qtqml-binding.html` —— Binding 元素、`when`、`restoreMode`、`delayed`
- `qtqml-syntax-propertybinding.html` —— 绑定语法、binding loop、`qt.qml.binding.removal` 调试
- `qml-qtqml-component.html` —— Component、`completed`/`destruction` 附加信号
- `qtqml-performance.html` —— 绑定性能与常见误区

项目内：

- `projects/01-bindings/01-binding实现指导.html` 第 6~10 步与 6.3 四个关键点
- `projects/01-bindings/02-binding自测解析.html` 三道机制自测题解析
