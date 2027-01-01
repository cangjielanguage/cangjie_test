// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC-PIPE-1: %run %run_opt %output %run_args 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE-1: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan Exception: tuple initializer
// ASSERT: scan-not core dumped
// ASSERT: scan-not stack trace

let ((a, b), c): ((Int64, Int64), Int64) = throw Exception("tuple initializer")

main() {
    println(a + b + c)
}
