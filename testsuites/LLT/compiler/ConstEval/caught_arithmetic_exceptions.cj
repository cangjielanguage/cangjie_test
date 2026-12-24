// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 %f -o %output 2>&1 | compare %f
// ASSERT: scan error: an exception was thrown while evaluating constant
// ASSERT: scan-not core dumped
// ASSERT: scan-not stack trace

// An interpreter-generated exception bypasses a typed handler across a call.
const func divide(a: Int64, b: Int64): Int64 { a / b }
const func caught(a: Int64, b: Int64): Int64 {
    try { divide(a, b) } catch (_: ArithmeticException) { -1 }
}
const RESULT = caught(1, 0)
main() { println(RESULT) }
