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
// ASSERT: scan GC1326-OK

// gc-issue-1326-for-exclave-no-ice: an exclave block in a for loop body compiles and runs
// Placing an exclave block inside a for loop body over a closed range is a legal form; the compile
// must not crash and the program must run to its end marker. Failure signal: if the for desugaring
// re-enters the exclave handling without support again, the compile ICEs and this case turns red.
// Steps:
//   1. Declare: func f(a: P @ local!) with for (_ in 0..=3) { exclave { println("iter") } }.
//   2. Trigger: run the program, which calls f and then prints the end marker.
//   3. Assert: run prints GC1326-OK; mapped to the ASSERT scan line.
class P {
    var age: Int64
    init(this @ local!, a: Int64) { exclave { this.age = a } }
    func ageOf(this @ local?): Int64 { age }
}

func f(a: P @ local!): Unit {
    for (_ in 0..=3) {
        exclave { println("iter") }
    }
}

main(): Int64 {
    f(P(1) @ local!)
    println("GC1326-OK")
    0
}
