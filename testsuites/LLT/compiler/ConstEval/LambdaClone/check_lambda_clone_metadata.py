# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Check observable metadata and folding of lambdas cloned during inlining."""

import re
import sys
from pathlib import Path


def stage(stem, name):
    paths = list(Path(stem + "_CHIR").glob("*_" + name + ".chirtxt"))
    assert len(paths) == 1, (name, paths)
    return paths[0].read_text(encoding="utf-8")


def function_headers(text):
    matches = list(re.finditer(r"(?m)^[^\n]*\bFunc (@[^\s(<]+)", text))
    result = {}
    for index, match in enumerate(matches):
        end = matches[index + 1].start() if index + 1 < len(matches) else len(text)
        header = text[match.start():end].split("{ Block Group:", 1)[0]
        if "packageName: default" in header:
            result[match.group(1)] = header
    return result


def check_constants(stem):
    headers = function_headers(stage(stem, "ClosureConversion"))
    clones = {name: header for name, header in headers.items() if re.search(r"\.\d+$", name)}
    assert clones, "The test did not exercise lambda cloning"
    for name, header in clones.items():
        assert "[compileTimeVal]" in header.splitlines()[0], (name, header)
    folded = stage(stem, "after_const_eval")
    expected = {"TRIGGER": 82, "Y": 3, "DEEP": 28, "CAPTURED": 12}
    llvm_files = list(Path(stem + "_IR").glob("*_Final/*.ll"))
    assert llvm_files, "Missing final LLVM IR"
    llvm = "\n".join(path.read_text(encoding="utf-8") for path in llvm_files)
    for name, value in expected.items():
        identifier = "_CN7default" + str(len(name)) + name + "E"
        assert re.search(r"(?m)^[^\n]*@" + identifier + r": Int64& = " + str(value) + r"i\b", folded), name
        assert re.search(r"(?m)^@" + identifier + r" = [^\n]*constant i64 " + str(value) + r"\b", llvm), name


def check_defaults(stem, keep_original):
    headers = function_headers(stage(stem, "ClosureConversion"))
    helpers = {name: header for name, header in headers.items() if name.startswith("@_CPI")}
    clones = [name for name in helpers if re.search(r"\.\d+$", name)]
    assert clones, ("The test did not retain a cloned default-value helper", helpers)
    if keep_original:
        assert len(clones) >= 2, ("Expected ordinary and generic default-value clones", helpers)
    host_pattern = r"paramDftValHostParam: (@[^\s\[]+)\[(%\d+)\]"
    for name, header in helpers.items():
        host = re.search(host_pattern, header)
        assert host, ("Default-value helper lost its host", name, header)
        host_name, parameter = host.groups()
        assert host_name in headers, (name, host_name)
        parameter_line = re.search(
            r"(?m)^\s*(?:\[[^\]]+\]\s*)*" + re.escape(parameter) + r"(?:\[[^\]]+\])?: [^\n]*",
            headers[host_name],
        )
        assert parameter_line, (name, host_name, parameter)
        reverse = re.search(r"paramDftValFunc: (@[^\s,]+)", parameter_line.group())
        assert reverse and reverse.group(1) == name, (name, host_name, parameter_line.group())
        if name in clones:
            assert re.search(r"\.\d+$", host_name), ("Clone still points to the original host", name, host_name)
    if keep_original:
        originals = [name for name in helpers if not re.search(r"\.\d+$", name)]
        assert originals, "Debug compilation should retain the original default-value helpers"
        for name in originals:
            host_name = re.search(host_pattern, helpers[name]).group(1)
            assert not re.search(r"\.\d+$", host_name), ("Original link was changed by cloning", name, host_name)


mode, argument = sys.argv[1:3]
if mode == "no-binary":
    assert not Path(argument).exists(), "Invalid const initialization produced a binary"
elif mode == "constants":
    check_constants(argument)
elif mode == "defaults":
    check_defaults(argument, "--keep-original" in sys.argv[3:])
else:
    raise AssertionError("Unknown check mode: " + mode)
