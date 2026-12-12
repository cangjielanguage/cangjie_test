// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -g %f -o %output 2>&1 | compare %f

const func shift(n: UInt64): Int64 { 1i64 >> n }
const C = shift(0x8000000000000000u64)
main() { println(C) }

// ASSERT: regex ArithmeticException: Overshift
// ASSERT: scan-not Internal error
// ASSERT: scan-not core dumped
