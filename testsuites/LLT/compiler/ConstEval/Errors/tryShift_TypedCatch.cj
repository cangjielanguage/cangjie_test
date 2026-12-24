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

// An invalid shift is also an interpreter-generated arithmetic exception.
const func shift(a: Int64, b: Int64): Int64 {
    try { a << b } catch (_: ArithmeticException) { 9 }
}
const RESULT = shift(1, 64)
main() { println(RESULT) }
