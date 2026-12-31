# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Check local foreign annotations without changing external C declarations."""

import re
import sys
from pathlib import Path

stem = sys.argv[1]
stages = list(Path(stem + "_CHIR").glob("*_Canonicalization.chirtxt"))
assert len(stages) == 1, stages
chir = stages[0].read_text(encoding="utf-8")
factories = set()
symbols = ["abs"] if "--only-abs" in sys.argv[2:] else ["f", "abc_tail", "xyz_tail", "abs"]
for symbol in symbols:
    declaration = re.search(
        r"(?m)^@AnnoFactoryFunc: (\S+)\n@FunctionTag[^\n]*\n"
        r"([^\n]*\bFunc @" + symbol + r"\(\n)"
        r"  @AnnoFactoryFunc: (\S+)\n  @ParameterTag[^\n]*\n"
        r"  [^\n]*%0\[x\]: Int32[^\n]*\n\): Int32[^\n]*",
        chir,
    )
    assert declaration, ("Missing function or parameter annotation", symbol)
    for attribute in ["[foreign]", "[imported]"]:
        assert attribute in declaration.group(2), (symbol, attribute)
    for factory in [declaration.group(1), declaration.group(3)]:
        assert factory not in factories, ("Annotation factories collide", factory)
        factories.add(factory)
        definition = re.search(r"(?m)^[^\n]*\bFunc @" + re.escape(factory) + r"\(\):[^\n]*", chir)
        assert definition and "kind: annoFactory" in definition.group(), factory
        assert "[imported]" not in definition.group(), factory

paths = list(Path(stem + "_IR").glob("*_Final/*.ll"))
assert paths, "Missing final LLVM IR"
llvm = "\n".join(path.read_text(encoding="utf-8") for path in paths)
assert re.search(r"(?m)^declare i32 @abs\(i32\)", llvm), "Preserve the C ABI declaration"
assert not re.search(r"(?m)^define [^\n]*@abs\(", llvm), "Do not synthesize a foreign body"
for factory in factories:
    assert re.search(r'(?m)^define [^\n]*@"?' + re.escape(factory) + r'"?\(', llvm), factory
