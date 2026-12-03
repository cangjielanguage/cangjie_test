/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan GC1352_SIZE=2

// gc-issue-1352-try-local-array-literal-ice: @local! Array literal declaration inside a try block compiles and runs
// Intent: Declaring an Array<Int64> @local! with a literal initializer inside a try block must compile without an intrinsic-invocation internal error and run to report the array size. The broken-function abort at the malloc.local.array intrinsic turns this case red.
// Steps:
//   1. Declare: main body with a try block declaring let a: Array<Int64> @local! = [1, 2].
//   2. Trigger: print GC1352_SIZE=${a.size} inside the try block.
//   3. Assert: run prints GC1352_SIZE=2; a compile-time intrinsic abort fails the case.

main(): Int64 {
    try {
        let a: Array<Int64> @local! = [1, 2]
        println("GC1352_SIZE=${a.size}")
    } catch (e: Exception) {
        println("caught")
    }
    return 0
}
