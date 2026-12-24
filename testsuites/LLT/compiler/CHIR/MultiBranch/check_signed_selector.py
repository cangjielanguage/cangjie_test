# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Verify the plugin exercises signed selectors and does not misdiagnose live cases."""

import glob
import json
from pathlib import Path
import re
import sys

paths = glob.glob(sys.argv[1])
assert len(paths) == 1, f"Expected one plugin CHIR dump, got {paths}"
dump = Path(paths[0]).read_text(encoding="utf-8")
expected = {f"signed_{bits}_{kind}" for bits in (8, 16, 32, 64)
            for kind in ("negative_one", "minimum", "positive", "default")}
seen = set()
for function in re.split(r"(?m)^(?=[^\n]*\bFunc @)", dump):
    heading, _, body = function.partition("\n")
    match = re.search(r"srcCodeIdentifier: (signed_(8|16|32|64)_\w+),", heading)
    if not match:
        continue
    name, bits = match.group(1), int(match.group(2))
    casts = re.findall(rf"(?m)^\s*(%\d+): Int{bits} = NumericCast\(", body)
    switches = [line for line in body.splitlines()
                if any(f"MultiBranch({value}," in line for value in casts)]
    assert len(switches) == 1, f"Missing signed Int{bits} MultiBranch in {name}"
    cases = {int(value) for value in re.findall(r"\[(\d+), #\d+\]", switches[0])}
    assert cases == {1, 1 << (bits - 1), (1 << bits) - 1}, (name, cases)
    seen.add(name)
assert seen == expected, f"Missing signed selectors: {expected - seen}"

source = Path(sys.argv[3]).read_text(encoding="utf-8").splitlines()
reachable = {i for i, line in enumerate(source, 1) if "// REACHABLE" in line}
text = Path(sys.argv[2]).read_text(encoding="utf-8").strip()
start = re.search(r'\{\s*"Diags"\s*:', text)
assert start, "Missing JSON diagnostics; unreachable-pattern checks must be enabled"
payload, _ = json.JSONDecoder().raw_decode(text[start.start():])
diags = payload.get("Diags", [])
assert any(d.get("DiagKind") == "chir_unreachable_pattern" for d in diags), \
    "Expected diagnostics for the deliberately unreachable control cases"
for diagnostic in diags:
    if diagnostic.get("DiagKind") == "chir_unreachable_pattern":
        line = diagnostic.get("Location", {}).get("Line")
        assert line not in reachable, f"Reachable case on line {line} diagnosed as unreachable"
