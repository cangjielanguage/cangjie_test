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
// ASSERT: scan GC1316 r0=111 r1=222
// ASSERT: scan GC1316-GOOD

// gc-issue-1316-nested-array-churn-stable: a nested Array @ local? keeps its inner elements intact under churn
// An outer Array<Array<Int64>> @ local? built from array literals must keep every inner array
// elements readable (111/222) after a GC churn loop. Failure signal: if the inner array references
// are lost again, the readback prints corrupted values and BAD and this case turns red.
// Steps:
//   1. Declare: a: Array<Array<Int64>> @local? = [i0, i1, [333, 3]] followed by a 2000000-iteration churn loop.
//   2. Trigger: run the program; it reads a[0][0] and a[1][0] after the churn.
//   3. Assert: run prints GC1316 r0=111 r1=222 and GC1316-GOOD; mapped to the ASSERT scan lines.
class Cell {
    var v: Int64
    init(x: Int64) { v = x }
}

main(): Int64 {
    let i0: Array<Int64> = [111, 1]
    let i1: Array<Int64> = [222, 2]
    let a: Array<Array<Int64>> @local? = [i0, i1, [333, 3]]
    var i: Int64 = 0
    while (i < 2000000) {
        let t = Cell(9)
        i += 1
    }
    let r0 = a[0][0]
    let r1 = a[1][0]
    println("GC1316 r0=${r0} r1=${r1}")
    if (r0 == 111 && r1 == 222) {
        println("GC1316-GOOD")
    } else {
        println("GC1316-BAD")
    }
    0
}
