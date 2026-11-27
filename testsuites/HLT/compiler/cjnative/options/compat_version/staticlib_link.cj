// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式生成的静态库可被链接并运行

// LEVEL: 0

// A static library built in compat mode must be linkable.
// DEPENDENCE: libfoo
// EXEC: %compiler %cmp_opt --compat-version 1.3 --output-type=staticlib -p libfoo -o lib%n.a
// EXEC: %compiler %cmp_opt --compat-version 1.3 %f lib%n.a -o %output
// RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan 1

import libfoo.*

main(): Int64 {
    println(foo())
    return 0
}
