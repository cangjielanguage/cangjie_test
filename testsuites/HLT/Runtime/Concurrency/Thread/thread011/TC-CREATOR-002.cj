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
// TC-CREATOR-002 crash point and birth point as two independent coordinates (deep crash inside a shared worker)
// with optimization off, 3 frames: worker@crash line -> dispatch::lambda.1@call line -> tail dispatch@spawn line
// lambda.1 because the plain closure tag occupies lambda.0; with O2 optimization on it collapses to one frame = dispatch@spawn line
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::worker\(Int64\)\(.*TC-CREATOR-002\.cj:24\)
// (not O2) ASSERT: regex at creator::dispatch::lambda\.1\(\)\(.*TC-CREATOR-002\.cj:33\)
// ASSERT: regex at creator::dispatch\([^)]*\)\(.*TC-CREATOR-002\.cj:30\)

package creator

func worker(n: Int64): Unit {
    throw Exception("t11-02")
}

func dispatch(orders: Array<Int64>): Unit {
    let tag = { x: Int64 => "o${x}" }
    let _ = tag(orders[0])
    let fut = spawn {
        let checked = orders[0] * 2
        let staged = checked + 1
        worker(staged)
    }
    try { fut.get() } catch (e: Exception) {}
}

main(): Int64 {
    dispatch([-1])
    return 0
}
