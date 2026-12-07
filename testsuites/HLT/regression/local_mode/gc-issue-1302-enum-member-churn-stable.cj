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
// ASSERT: scan GC1302-A 7

// gc-issue-1302-enum-member-churn-stable: an enum @ local! member survives memory churn
// Storing a class in an enum member of a local!-mode class and rebuilding it under GC churn must keep
// the stored enum readable with its payload intact (c.v = 7). Failure signal: if the enum member write
// path drops its GC registration again, the run crashes or prints a corrupted payload and this case
// turns red.
// Steps:
//   1. Declare: class K with enum member e holding C, rewritten inside poke() before and after churn(50000).
//   2. Trigger: run the program; poke prints the payload read back from e after the churn loop.
//   3. Assert: run prints GC1302-A 7; mapped to the ASSERT scan line.
class C {
    var v: Int64
    init(this @ local!) { exclave { v = 7 } }
}
enum E { A(C) | B(C) }
class K {
    var e: E
    init(this @ local!) { exclave { e = E.A(C() @local!) } }
    func poke(this @ local!): Unit {
        exclave {
            e = E.A(C() @local!)
            churn(50000)
            match (e) {
                case A(c) => println("GC1302-A ${c.v}")
                case B(c) => println("GC1302-B ${c.v}")
            }
        }
    }
}
func churn(n: Int64): Unit {
    var i: Int64 = 0
    while (i < n) {
        let a = Array<Int64>(256, {j => j})
        i = i + 1
    }
}
main(): Unit {
    let k = K() @local!
    k.poke()
}
