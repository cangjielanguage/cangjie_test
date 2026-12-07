/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-035 spawn and throw on the same line: two coordinates share one line
// with optimization off: entry lambda frame and creator frame both at the spawn line, different symbols, no merging
// with O2 optimization on: single collapsed frame at the same line (the creator frame)
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-035\.cj:24\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-035\.cj:24\)
// ASSERT: scan-1 at creator::main()

package creator

main(): Int64 {
    let fut = spawn { throw Exception("t11-35") }
    try { fut.get() } catch (e: Exception) {}
    return 0
}
