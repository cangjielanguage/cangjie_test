/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f
// EXEC: %run %run_opt %n.%suffix %run_args 2>&1 | compare %f
// ASSERT: scan An exception has occurred
// ASSERT: scan StackOverflowError
// ASSERT: scan  at default.deep(Int64)
// ASSERT: scan SOE printed, survived

// Test description: StackOverflowError.printStackTrace must keep working in the
// normal scenario (frames present) and must never itself crash (issue 3064: the
// all-frames-filtered empty-trace case is guarded in std.core).

func deep(n: Int64): Int64 {
    return deep(n + 1)
}

main(): Int64 {
    try {
        deep(0)
    } catch (e: StackOverflowError) {
        e.printStackTrace()
        println("SOE printed, survived")
    }
    return 0
}
