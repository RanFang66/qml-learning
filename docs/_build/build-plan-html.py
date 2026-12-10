#!/usr/bin/env python3
"""把 QML学习方案.md 渲染成手机友好的 QML学习方案.html。

用法（仓库根目录或任意目录）：
    python docs/_build/build-plan-html.py

依赖：pandoc 3.x（默认在 PATH；找不到时尝试 Windows 常见安装路径）。
Markdown 是唯一事实来源，改完 md 后重新跑本脚本即可。
"""

import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SRC = ROOT / "QML学习方案.md"
OUT = ROOT / "QML学习方案.html"
TEMPLATE = HERE / "plan-template.html"

TITLE = "QML 学习方案：从 Qt Widgets 到「QML 前端 + C++ 业务」"
# 从这一节开始进正文：上面的 H1 与「目录」由模板负责
BODY_START = "## 0. 先读这一页"

PANDOC_FALLBACKS = [
    Path(r"C:/Program Files/Pandoc/pandoc.exe"),
    Path(r"C:/Program Files (x86)/Pandoc/pandoc.exe"),
]


def find_pandoc() -> str:
    exe = shutil.which("pandoc")
    if exe:
        return exe
    for p in PANDOC_FALLBACKS:
        if p.exists():
            return str(p)
    sys.exit("找不到 pandoc。安装：winget install --id JohnMacFarlane.Pandoc")


def main() -> None:
    if not SRC.exists():
        sys.exit(f"找不到源文件：{SRC}")

    src = SRC.read_text(encoding="utf-8")
    idx = src.find(BODY_START)
    if idx < 0:
        sys.exit(f"源文件里找不到正文起点：{BODY_START!r}")

    body_md = HERE / "_body.md"
    body_md.write_text(src[idx:], encoding="utf-8")

    cmd = [
        find_pandoc(), str(body_md),
        "-f", "gfm",
        "-t", "html5",
        "--standalone",
        "--template", str(TEMPLATE),
        "--toc",
        "--toc-depth=2",
        "--metadata", f"title={TITLE}",
        "--wrap=none",
        "--highlight-style=tango",
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
    if res.returncode != 0:
        sys.exit(res.stderr)

    html = res.stdout
    # 宽表格加横向滚动容器（手机上可左右滑动）
    html, tables = re.subn(
        r"<table>.*?</table>",
        lambda m: '<div class="table-wrap">' + m.group(0) + "</div>",
        html,
        flags=re.S,
    )
    OUT.write_text(html, encoding="utf-8")
    body_md.unlink(missing_ok=True)

    stats = {
        "h2": len(re.findall(r"<h2 ", html)),
        "h3": len(re.findall(r"<h3 ", html)),
        "h4": len(re.findall(r"<h4 ", html)),
        "tables": tables,
        "code_blocks": len(re.findall(r"<pre ", html)),
    }
    print(f"已生成 {OUT.relative_to(ROOT)}（{OUT.stat().st_size} 字节）")
    print("结构统计：", stats)


if __name__ == "__main__":
    main()
