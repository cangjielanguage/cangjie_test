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
// ASSERT: scan GC1318 r0=42, r2=44
// ASSERT: scan GC1318-GOOD

// gc-issue-1318-tuple-array-churn-stable: an Array @ local? of tuples holding class elements survives churn
// An Array<(Int64, Cell)> @ local? must keep both the tuple slots and their class references readable
// (42/44) after a GC churn loop. Failure signal: if the element registration drops again, the readback
// prints corrupted values and BAD and this case turns red.
// Steps:
//   1. Declare: a: Array<(Int64, Cell)> @local? = [(1, Cell(42)), (2, Cell(43)), (3, Cell(44))] followed by a 2000000-iteration churn loop.
//   2. Trigger: run the program; it reads a[0][1].v and a[2][1].v after the churn.
//   3. Assert: run prints GC1318 r0=42, r2=44 and GC1318-GOOD; mapped to the ASSERT scan lines.
class Cell {
    var v: Int64
    init(x: Int64) { v = x }
}

main(): Int64 {
    let a: Array<(Int64, Cell)> @local? = [(1, Cell(42)), (2, Cell(43)), (3, Cell(44))]
    var i: Int64 = 0
    while (i < 2000000) {
        let t = Cell(9)
        i += 1
    }
    let r0 = a[0][1].v
    let r2 = a[2][1].v
    println("GC1318 r0=${r0}, r2=${r2}")
    if (r0 == 42 && r2 == 44) {
        println("GC1318-GOOD")
    } else {
        println("GC1318-BAD")
    }
    0
}
