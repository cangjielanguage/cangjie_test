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
// TC-CREATOR-006 line precision when plain closures consume lambda numbering
// two plain closures take lambda.0/1, spawnA=lambda.2 spawnB=lambda.3, both threads crash
// with optimization off: entry frame names pinned to lambda.2/lambda.3 and tail lines to each spawn line; with O2 optimization on the tails survive and the entry lambdas collapse
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::dispatch::lambda\.2\(\)\(.*TC-CREATOR-006\.cj:34\)
// (not O2) ASSERT: regex at creator::dispatch::lambda\.3\(\)\(.*TC-CREATOR-006\.cj:38\)
// ASSERT: regex at creator::dispatch\(Int64\)\(.*TC-CREATOR-006\.cj:33\)
// ASSERT: regex at creator::dispatch\(Int64\)\(.*TC-CREATOR-006\.cj:37\)

package creator

func worker(n: Int64): Unit {
    throw Exception("t11-05")
}

func dispatch(mode: Int64): Unit {
    let tag = { x: Int64 => "o${x}" }
    let cmp = { a: Int64, b: Int64 => a - b }
    let _ = tag(mode)
    let _ = cmp(mode, 1)
    let f1 = spawn {
        worker(1)
    }
    try { f1.get() } catch (e: Exception) {}
    let f2 = spawn {
        worker(-5)
    }
    try { f2.get() } catch (e: Exception) {}
}

main(): Int64 {
    dispatch(0)
    return 0
}
