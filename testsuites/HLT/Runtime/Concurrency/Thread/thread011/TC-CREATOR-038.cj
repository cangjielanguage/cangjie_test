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
// TC-CREATOR-038 new exception thrown inside catch: crash point = the new construction point
// with optimization off: report = coordinates of the new exception construction (the catch line becomes the crash line); the first throw line must not appear; creator frame unchanged
// with O2 optimization on: single collapsed frame = main@spawn line; the pcArray belongs to the exception object, so a new object reports its own construction coordinates
// ASSERT: regex An exception has occurred
// ASSERT: scan IllegalStateException
// (not O2) ASSERT: regex at creator::main::lambda\.0\(\)\(.*TC-CREATOR-038\.cj:29\)
// ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-038\.cj:25\)
// ASSERT: regex-not \.cj:27\)

package creator

main(): Int64 {
    let fut = spawn {
        try {
            throw Exception("t11-38-first")
        } catch (e: Exception) {
            throw IllegalStateException("t11-38-second")
        }
    }
    try { fut.get() } catch (e: Exception) {}
    return 0
}
