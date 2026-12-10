# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import re
import sys
from pathlib import Path

text = Path(sys.argv[1]).read_text()
expected = {
    "explicit": 1,
    "optional": 1,
    "explicitOptional": 1,
    "branch": 2,
    "explicitBranch": 2,
    "fromLoop": 2,
    "generic": 1,
    "nested": 1,
    "same": 0,
    "heap": 0,
    "copyMode": 0,
    "noncopy": 0,
    "externalStruct": 0,
    "externalCleanup": 0,
    "externalGeneric": 0,
    "abrupt": 0,
    "already": 0,
    "existing": 1,
}
for name, count in expected.items():
    match = re.search(r"(?m)^( *)FuncDecl: " + name + r" .*\{", text)
    assert match, name
    end = text.index("\n" + match[1] + "}", match.end())
    body = text[match.end():end]
    actual = body.count("ExclaveExpr")
    assert actual == count, (name, actual, count)
    assert "RefExpr: Some" not in body, name
