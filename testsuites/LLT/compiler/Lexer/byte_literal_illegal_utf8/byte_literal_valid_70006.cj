// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression guard for issue #2033: valid ASCII byte literals keep compiling
// and producing the expected runtime values.
// EXEC: %compiler %f -o %output
// EXEC-PIPE-0: %run %run_opt %output %run_args 2>&1 | compare %f

main(): Int64 {
    let a: UInt8 = b'A'
    let b: UInt8 = b'\u{7F}'
    let c: UInt8 = b'\0'
    println("A=${a}")
    println("B=${b}")
    println("C=${c}")
    return 0
}

// ASSERT: scan A=65
// ASSERT: scan B=127
// ASSERT: scan C=0
