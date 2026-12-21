// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// An unused atomic load must not be erased by EraseUselessLoad.
// https://gitcode.com/Cangjie/cangjie_compiler/issues/1731

// EXEC-PIPE: %compiler %cmp_opt %enableO2 --dump-ir --dump-to-screen %f 2>&1 | compare %f
// EXEC-PIPE: %compiler %cmp_opt -Os --dump-ir --dump-to-screen %f 2>&1 | compare %f
// EXEC-PIPE: %compiler %cmp_opt -Oz --dump-ir --dump-to-screen %f 2>&1 | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output %run_args

// ASSERT: regex %\d+ = load atomic i64, i64 addrspace\(1\)\* %\d+ seq_cst

import std.sync.*

main() {
    let a = AtomicInt64(1)
    a.load()
    println("done")
}
