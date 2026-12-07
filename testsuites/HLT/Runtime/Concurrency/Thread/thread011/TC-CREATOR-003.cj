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
// TC-CREATOR-003 two spawn statements in one function spawn separate crashing threads, each tail frame points to its own spawn line
// with optimization off: entry frames lambda.0@call line A and lambda.1@call line B, tails = dispatch@each spawn line
// with O2 optimization on: entry lambdas collapse, both tails still = dispatch@each spawn line
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::dispatch::lambda\.0\(\)\(.*TC-CREATOR-003\.cj:33\)
// (not O2) ASSERT: regex at creator::dispatch::lambda\.1\(\)\(.*TC-CREATOR-003\.cj:38\)
// ASSERT: regex at creator::dispatch\(Int64\)\(.*TC-CREATOR-003\.cj:32\)
// ASSERT: regex at creator::dispatch\(Int64\)\(.*TC-CREATOR-003\.cj:37\)

package creator

func worker(n: Int64): Unit {
    if (n < 0) {
        throw Exception("t11-03")
    }
}

func dispatch(mode: Int64): Unit {
    if (mode == 0) {
        let f = spawn {
            worker(-1)
        }
        try { f.get() } catch (e: Exception) {}
    } else {
        let f = spawn {
            worker(-2)
        }
        try { f.get() } catch (e: Exception) {}
    }
}

main(): Int64 {
    dispatch(0)
    dispatch(1)
    return 0
}
