/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-001 inline-lambda spawn with an uncaught exception: creator frame appended at the report tail
// with optimization off: entry lambda frame@crash line + creator frame@spawn line; with O2 optimization on: stack capture collapses to one frame = creator frame
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-001\.cj:24\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-001\.cj:23\)
// ASSERT: scan-1 at creator::main()

package creator

main(): Int64 {
    let fut = spawn {
        throw Exception("t11-01")
    }
    try { fut.get() } catch (e: Exception) {}
    return 0
}
