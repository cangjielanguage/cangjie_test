// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容模式生成的 dylib 可被链接并运行

// LEVEL: 0

// A dylib built in compat mode must be linkable.
// DEPENDENCE: libfoo
// (not Windows)EXEC: %compiler %cmp_opt --compat-version 1.3 --output-type=dylib -p libfoo -o lib%n.%dylib_suffix
// (not Windows)EXEC: %compiler %cmp_opt --compat-version 1.3 -L. -l%n %f -o %output
// (not Windows)RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan 1

import libfoo.*

main(): Int64 {
    println(foo())
    return 0
}
