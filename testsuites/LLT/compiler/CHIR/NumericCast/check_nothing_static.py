# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Verify that Nothing ClassStaticCasts survive the plugin checker and are then removed."""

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


raw = read_dump(sys.argv[1])
cleaned = read_dump(sys.argv[2])
for name in ("static_nothing_class", "static_nothing_tuple", "static_nothing_function"):
    function = body(raw, name)
    source = re.search(r"(%\d+)(?:\[[^\]]*\])?: Nothing", function)
    assert source is not None, function
    assert "= ClassStaticCast(" + source[1] + ")" in function, function
    assert "ClassStaticCast(" not in body(cleaned, name), body(cleaned, name)
