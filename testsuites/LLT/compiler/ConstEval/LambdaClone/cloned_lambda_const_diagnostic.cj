// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: check_lambda_clone_metadata.py
// EXEC-PIPE-1: %compiler %cmp_opt -O2 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 %disableFuncInlining %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 -g %f -o %output 2>&1 | compare %f
// EXEC: %python check_lambda_clone_metadata.py no-binary %output
// ASSERT: scan error: an exception was thrown while evaluating constant
// ASSERT: scan arr[fact(3)]
// ASSERT: scan note: IndexOutOfBoundsException

// Inlining TRIGGER must preserve the cloned lambda's compile-time flag so Y is diagnosed.
const func fact(n: Int64): Int64 {
    if (n <= 1) { 1 } else { n * fact(n - 1) }
}
const func access(): Int64 {
    let arr: VArray<Int64, $3> = [1, 2, 3]
    arr[fact(3)]
}
const TRIGGER: Int64 = ({ =>
    let inner = { => 41 }
    inner() + inner()
})()
const Y: Int64 = access()
main(): Int64 {
    println(TRIGGER)
    println(Y)
    return 0
}
