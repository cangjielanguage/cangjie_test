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
// TC-CREATOR-037 in-body catch rethrows the same object: rethrow does not refill
// with optimization off: report frames = construction-time coordinates (first throw line); the rethrow line must not appear; the creator frame survives
// with O2 optimization on: single collapsed frame = main@spawn line
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-037\.cj:26\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-037\.cj:24\)
// ASSERT: regex-not \.cj:28\)

package creator

main(): Int64 {
    let fut = spawn {
        try {
            throw Exception("t11-37-first")
        } catch (e: Exception) {
            throw e
        }
    }
    try { fut.get() } catch (e: Exception) {}
    return 0
}
