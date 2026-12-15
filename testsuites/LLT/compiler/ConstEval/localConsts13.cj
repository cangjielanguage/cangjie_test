// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan result: 6, 6

const func globalSum(): Int64 {
    const ((a, b), c) = ((1, 2), 3)
    a + b + c
}

main(): Int64 {
    const func localSum(): Int64 {
        const ((a, b), c) = ((1, 2), 3)
        a + b + c
    }
    const fromGlobal = globalSum()
    const fromLocal = localSum()
    println("result: ${fromGlobal}, ${fromLocal}")
    0
}
