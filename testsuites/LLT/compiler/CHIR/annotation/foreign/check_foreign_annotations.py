# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Check that foreign target validation preserves the existing runtime declarations."""

import re
import sys
from pathlib import Path

stem = sys.argv[1]
stages = list(Path(stem + "_CHIR").glob("*_Canonicalization.chirtxt"))
assert len(stages) == 1, stages
chir = stages[0].read_text(encoding="utf-8")
symbols = ["abs"] if "--only-abs" in sys.argv[2:] else ["f", "abs"]
for symbol in symbols:
    declaration = re.search(
        r"(?m)^([^\n]*\bFunc @" + symbol + r"\(\n)"
        r"(.*?)^\): Int32[^\n]*",
        chir,
        re.DOTALL,
    )
    assert declaration, ("Missing foreign declaration", symbol)
    for attribute in ["[foreign]", "[imported]"]:
        assert attribute in declaration.group(1), (symbol, attribute)
    assert "%0[x]: Int32" in declaration.group(2), symbol
    prefix = chir[:declaration.start()].rsplit("\n\n", 1)[-1]
    assert "@AnnoFactoryFunc:" not in prefix + declaration.group(), (
        "Do not generate runtime annotation factories for foreign declarations or parameters", symbol
    )

paths = list(Path(stem + "_IR").glob("*_Final/*.ll"))
assert paths, "Missing final LLVM IR"
llvm = "\n".join(path.read_text(encoding="utf-8") for path in paths)
assert re.search(r"(?m)^declare i32 @abs\(i32\)", llvm), "Preserve the C ABI declaration"
for symbol in symbols:
    assert not re.search(r"(?m)^define [^\n]*@" + symbol + r"\(", llvm), (
        "Do not synthesize a foreign body", symbol
    )
