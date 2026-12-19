# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import re
import sys
from pathlib import Path


paths = list(Path(sys.argv[1]).glob("*_Devirtualization.chirtxt"))
assert len(paths) == 1, f"Expected one devirtualization dump, got {paths}"
text = paths[0].read_text(encoding="utf-8")
lines = text.splitlines()
found = set()
for index, line in enumerate(lines):
    match = re.match(r"^.*\bFunc (@_CI[^\s(]+)\(", line)
    if match is None:
        continue
    end = index + 1
    while end < len(lines) and not lines[end].startswith("{"):
        end += 1
    header = "\n".join(lines[index:end])
    symbol = match.group(1)
    assert "[generic_instantiated]" in line, header
    assert "[internal]" in line, header
    assert "[noReflectInfo]" in line, header
    for attribute in ("public", "protected", "private", "virtual", "final", "override", "redef"):
        assert f"[{attribute}]" not in line, header
    assert "declaredParent:" in header, header
    assert re.search(r"\bApply\([^\n]*->" + re.escape(symbol) + r"[,)]", text), symbol
    for method in ("bump", "read", "readValue"):
        if f"srcCodeIdentifier: {method}," in header:
            found.add(method)
            if method == "bump":
                assert "[mut]" in line, header
                assert re.search(r"Struct-[^\n]*Counter[^\n]*<Int64>&", header), header
            elif method == "readValue":
                assert "[mut]" not in line, header
                assert re.search(r"Struct-[^\n]*ValueHolder[^\n]*<Struct-[^\n]*String[^\n]*>", header), header
                receiver = lines[index + 1]
                assert "&" not in receiver, header

assert found == {"bump", "read", "readValue"}, f"Missing member specializations: {found}"
print("Verified mut and non-mut member specializations")
