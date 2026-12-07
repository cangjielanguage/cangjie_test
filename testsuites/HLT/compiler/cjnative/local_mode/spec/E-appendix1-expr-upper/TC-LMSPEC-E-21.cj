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
// ASSERT: scan PASS-E-21

// TC-LMSPEC-E-21: for-in iterates ~local and @local? arrays with pattern-rule element modes
// Intent: A for loop accepts an iterable of any mode; the loop variable binds by the pattern rule, so @~local array elements sink to a @~local parameter and @local? array elements sink to a @local? parameter, and the where clause takes a Bool of any mode. A regression in any leg turns this case red.
// Steps:
//   1. Declare: for-in iterable/element/where mode freedom; the body accumulates sunk element values.
//   2. Trigger: arr1 = [C(), C()] (~local): for (c in arr1) { s += sinkT(c) }; arr2: Array<C> @local? = [C(), C()]: for (c in arr2 where c.v > 0) { s += sinkQ(c) }; each element contributes v=1, total 4.
//   3. Assert: the run prints PASS-E-21 exactly when s == 4.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

func sinkT(c: C @ ~local): Int64 { return c.v }
func sinkQ(c: C @ local?): Int64 { return c.v }

main(): Int64 {
    let arr1 = [C(), C()]
    let arr2: Array<C> @ local? = [C(), C()]
    var s: Int64 = 0
    for (c in arr1) { s = s + sinkT(c) }
    for (c in arr2 where c.v > 0) { s = s + sinkQ(c) }
    if (s == 4) {
        println("PASS-E-21")
    } else {
        println("BAD-E-21")
    }
    return 0
}
