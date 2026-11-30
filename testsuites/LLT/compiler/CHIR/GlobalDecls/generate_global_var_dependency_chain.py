#!/usr/bin/env python3
# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

from pathlib import Path


COUNT = 32768
VARS_PER_FILE = 1024

out = Path("generated_globals")
out.mkdir(exist_ok=True)
for start in range(0, COUNT, VARS_PER_FILE):
    declarations = "".join(
        f"var g{i}: Int64 = {i}\n"
        for i in range(start, min(start + VARS_PER_FILE, COUNT))
    )
    (out / f"globals_{start // VARS_PER_FILE:04d}.cj").write_text(
        "package globals\n" + declarations, encoding="utf-8"
    )

(out / "main.cj").write_text(
    f"""package globals

main(): Int64 {{
    if (g0 != 0 || g{COUNT // 2} != {COUNT // 2} || g{COUNT - 1} != {COUNT - 1}) {{
        return 1
    }}
    println(g{COUNT - 1})
    return 0
}}
""",
    encoding="utf-8",
)
