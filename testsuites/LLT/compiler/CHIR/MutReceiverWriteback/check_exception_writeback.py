# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Check that both exits copy the boxed receiver back to its generic field."""

import re
import sys
from pathlib import Path


def blocks(text, pattern):
    matches = list(re.finditer(pattern, text, re.MULTILINE))
    return {
        match.group(1): text[match.start():matches[i + 1].start() if i + 1 < len(matches) else len(text)]
        for i, match in enumerate(matches)
    }


stem = sys.argv[1]
identifier = "_CN7default6HolderIG_E4bumpHv"
stages = list(Path(stem + "_CHIR").glob("*_Canonicalization.chirtxt"))
assert len(stages) == 1, stages
chir = stages[0].read_text(encoding="utf-8")
function = re.search(r"(?ms)^[^\n]*\bFunc @" + identifier + r"\(.*?^}", chir)
assert function, "Missing generic Holder.bump"
chir = function.group()
field = re.search(r"(%\d+): [^\n]* = GetElementRef\((%\d+), 0\)", chir)
assert field, "The test must call mut on the original generic field"
storage, owner = field.groups()
cast = re.search(r"(%\d+): [^\n]* = CastToConcrete\(" + storage + r"\)", chir)
assert cast, "The test must exercise receiver boxing"
receiver = cast.group(1)
call = re.search(r"TryInvoke\([^\n]*, " + receiver + r", normal: #(\d+), exception: #(\d+)\)", chir)
assert call, "The boxed mut call needs explicit normal and exception exits"
assert " = Invoke(" not in chir
assert chir.count("StoreElementRef(") == 2, "Expected one writeback per exit"
chir_blocks = blocks(chir, r"^Block #(\d+):[^\n]*\n")
for successor in call.groups():
    block = chir_blocks[successor]
    value = re.search(r"(%\d+): [^\n]* = CastToGeneric\(" + receiver + r"\)", block)
    assert value, ("Missing updated receiver", block)
    store = "StoreElementRef(" + value.group(1) + ", " + owner + ", 0)"
    assert store in block, ("Writeback must target the original owner and field", block)
error = chir_blocks[call.group(2)]
caught = re.search(r"(%\d+): [^\n]* = Intrinsic\(beginCatch, %\d+\)", error)
assert caught and "exceptions: [All]" in error, error
assert error.index("beginCatch") < error.index("StoreElementRef(") < error.index("RaiseException(")
assert "RaiseException(" + caught.group(1) + ")" in error, "Propagate the caught exception"

llvm_functions = []
for path in Path(stem + "_IR").glob("*_Final/*.ll"):
    llvm_functions.extend(re.findall(
        r"(?ms)^define [^\n]*@" + identifier + r"\(.*?^}", path.read_text(encoding="utf-8")))
assert len(llvm_functions) == 1, "Missing final LLVM Holder.bump"
llvm = llvm_functions[0]
invoke = re.search(r"\binvoke\b[^\n]*\n\s*to label %([\w.$-]+) unwind label %([\w.$-]+)", llvm)
assert invoke, "The mut call must reach a local exception cleanup"
llvm_blocks = blocks(llvm, r"^([\w.$-]+):[^\n]*\n")
for start, terminator in zip(invoke.groups(), [r"\bret void\b", r"@llvm\.cj\.throw\.exception\("]):
    pending = [(start, False)]
    visited = set()
    exits = 0
    while pending:
        label, written = pending.pop()
        if (label, written) in visited:
            continue
        visited.add((label, written))
        block = llvm_blocks[label]
        written |= bool(re.search(r"@llvm\.cj\.gcwrite\.(?:generic|ref)\(", block))
        if re.search(terminator, block):
            assert written, ("Call exit bypasses receiver writeback", start, block)
            exits += 1
            continue
        successors = re.findall(r"label %([\w.$-]+)", block)
        assert successors, ("Unexpected cleanup exit", block)
        pending.extend((target, written) for target in successors)
    assert exits, ("Cleanup never reaches its original exit", start)
