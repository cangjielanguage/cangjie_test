#!/usr/bin/env python3
# -*- coding: utf-8 -*-
#
# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os

# Deep enough to overflow the stack of every parsing thread.
DEPTH = 25000

os.makedirs("parallel_src", exist_ok=True)
os.makedirs("parallel_tmp", exist_ok=True)
for name in ("a", "b", "c", "d"):
    with open(os.path.join("parallel_src", name + ".cj"), "w") as f:
        f.write("package parallel_src\n")
        f.write("func f_{}(): Int64 {{\n".format(name))
        f.write("    return " + "(" * DEPTH + "1" + ")" * DEPTH + "\n")
        f.write("}\n")
