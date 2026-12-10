# QML 学习工程

从 Qt Widgets 转向「QML 前端 + C++ 业务」，最终目标是把 `DeviceConsole` 部署到 RD-RK3588 板端。

- 学习计划：[`QML学习方案.md`](QML学习方案.md)（16 周 / 4 阶段 / P1~P14）
- 手机阅读版：[`QML学习方案.html`](QML学习方案.html)（由 md 渲染，含目录、可离线存 PDF；改 md 后运行 `python docs/_build/build-plan-html.py` 重新生成）
- 环境：Qt 6.12.1 + CMake + Ninja + C++20（Windows 用 llvm-mingw，Ubuntu 26.04 用 gcc）
- 板端：RD-RK3588（厂商 Linux SDK），第 14~16 周上板

## 怎么用这套资料

每个练习项目都由 AI 写一份**实现指导文档**，我按文档一步步自己写代码。文档里有步骤、知识点解释、检查点和验收清单，参考代码在折叠块里，先自己写、卡住再展开。

| 周 | 项目 | 指导文档 | 状态 |
|---|---|---|---|
| 1 | P1 绑定实验台 | [01-binding实现指导.html](projects/01-bindings/01-binding实现指导.html) | 待我实现 |
| 2 | P2 响应式仪表盘外壳 | `projects/02-shell/02-shell实现指导.html` | 未开始 |
| 3 | P3 组件库 + 主题 | `projects/03-components/03-components实现指导.html` | 未开始 |
| 4~13 | P4~P13 | `projects/0X-*/...` | 未开始 |
| 14~16 | P14 RK3588 上板 | `projects/14-rk3588/...` | 未开始 |

## 开发环境

- VS Code 配置（Windows + Ubuntu 双平台：扩展、presets、settings/tasks/launch、qmlls、排错表）：[`docs/vscode-setup.html`](docs/vscode-setup.html)
- 配置已进 git：`.vscode/`（跨平台）+ 各项目的 `CMakePresets.json`（按操作系统自动选 `windows` / `linux` preset）。
- 关键点：构建类型必须用 `RelWithDebInfo`（官方 Qt 包不含 Debug 版 DLL）；Windows 调试用 `lldb-mi.exe`（llvm-mingw 没有 gdb），Ubuntu 用 `gdb`。

## 构建单个项目

每个项目都是独立可构建的 CMake 工程，构建目录统一放 `build/<项目名>`，由 `CMakePresets.json` 里的 `binaryDir` 决定。

```bash
# Windows（Git Bash）：cmake 不在 PATH，用 Qt 自带的全路径
cd projects/01-bindings
D:/Qt/Tools/CMake_64/bin/cmake.exe --preset windows
D:/Qt/Tools/CMake_64/bin/cmake.exe --build --preset windows
D:/Qt/Tools/CMake_64/bin/cmake.exe --build --preset windows --target BindingsLab_qmllint

# Ubuntu 26.04（cmake 在 PATH 里）
cd projects/01-bindings
cmake --preset linux
cmake --build --preset linux
cmake --build --preset linux --target BindingsLab_qmllint
```

> 运行时需要 Qt 运行库：Windows 可把 `D:/Qt/6.12.1/llvm-mingw_64/bin` 加进 PATH，或用 `windeployqt` 部署；Ubuntu 在线安装版需要 `LD_LIBRARY_PATH=~/Qt/6.12.1/gcc_64/lib`。
> VS Code 里直接 `Ctrl+Shift+B` 构建、`F5` 调试即可，任务与调试配置会自动跟随本机 preset。
