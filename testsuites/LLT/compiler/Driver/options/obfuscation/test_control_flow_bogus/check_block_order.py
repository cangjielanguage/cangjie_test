# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import re
import sys


def functions(path):
    text = open(path, encoding="utf-8").read()
    result = {}
    for match in re.finditer(r"^define .*?@([^\s(]+).*?\{\n(.*?)^\}", text, re.M | re.S):
        result[match.group(1)] = re.findall(r"^([A-Za-z0-9_.$-]+):", match.group(2), re.M)
    return result


base = functions(sys.argv[1])
obf = functions(sys.argv[2])
checked = 0
changed = 0
for name, labels in base.items():
    if name not in obf:
        continue
    common = set(labels)
    obf_labels = [label for label in obf[name] if label in common]
    base_labels = [label for label in labels if label in set(obf_labels)]
    if not base_labels:
        continue
    checked += 1
    if base_labels != obf_labels:
        changed += 1

if not checked:
    print("no comparable functions")
    sys.exit(1)
if not changed:
    print("basic block order unchanged")
    sys.exit(1)
