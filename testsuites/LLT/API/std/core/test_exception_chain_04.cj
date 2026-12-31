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
// ASSERT: scan Caused by: Exception: B
// ASSERT: scan causedBy chain too deep, printing stopped
// ASSERT: scan survived

// Test description: printStackTrace must not recurse infinitely on a circular
// causedBy chain (issue #3061). Before the fix the process crashed with a
// stack overflow; after the fix printing stops at the depth bound and the
// process survives.

main(): Int64 {
    let a = Exception("A")
    let b = Exception("B")
    a.causedBy = b
    b.causedBy = a
    a.printStackTrace()
    println("survived")
    return 0
}
