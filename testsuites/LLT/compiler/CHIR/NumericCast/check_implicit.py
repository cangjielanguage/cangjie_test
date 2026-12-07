# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Check cast selection and Nothing casts before and after control-flow cleanup."""

import glob
import re
import sys
from pathlib import Path


def read_dump(pattern):
    files = glob.glob(pattern)
    assert len(files) == 1, files
    return Path(files[0]).read_text(encoding="utf-8")


def body(text, name):
    for function in re.split(r"(?m)^(?=.*\bFunc @)", text):
        if "srcCodeIdentifier: " + name + "," in function:
            return function
    raise AssertionError("missing function " + name)


text = read_dump(sys.argv[1])
for name in ("runeMatch", "boolOrMatch", "runeToInt"):
    function = body(text, name)
    assert "= NumericCast(" in function, function
    assert "= ClassStaticCast(" not in function, function
assert "= ClassStaticCast(" in body(text, "enumMatch")
assert "= ClassStaticCast(" in body(text, "payloadMatch")

cleaned = read_dump(sys.argv[2])
for name, kind, target in (
    ("convertNothingPlain", "NumericCast", "Int32"),
    ("convertNothing", "TryNumericCast", "Int32"),
    ("convertReturn", "NumericCast", "UInt32"),
):
    function = body(text, name)
    sources = re.findall(r"(%\d+): Nothing\s*=", function)
    assert any(
        re.search(r": " + target + r" = " + kind + r"\(" + re.escape(source) + r"(?:,|\))", function)
        for source in sources
    ), function
    assert "NumericCast(" not in body(cleaned, name), body(cleaned, name)
