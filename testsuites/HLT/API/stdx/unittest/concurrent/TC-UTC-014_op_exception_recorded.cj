/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan bs_passed=false
// ASSERT: scan Actor actor_0: IndexOutOfBoundsException: Index out of bounds: index is '-1', but array size is '4'.

// TC-UTC-014: an operation's exception becomes its recorded result
// Intent: Pin that an operation throwing IndexOutOfBoundsException (subscript at index -1 on a size-4 array) does not crash the framework: the scenario reports passed=false and the report renders the exception verbatim under the throwing actor's name; a framework crash or a mangled message means the recorded-result path broke.
// Spec: stress_testing.md section 4.7 (broken stack original form)
// Steps:
//   1. Declare: a BrokenStack state holding a four-element Array and a popAt(v) that subscripts it; two actors pop at -1 and at 0; the report is the assertion surface.
//   2. Trigger: run the scenario 50 iterations in PCT mode; the first failing iteration stops the run.
//   3. Assert: scan "bs_passed=false"; scan "Actor actor_0: IndexOutOfBoundsException: Index out of bounds: index is '-1', but array size is '4'." verbatim — actor_0 is the first-declared actor.

import std.sync.*
import stdx.unittest.concurrent.*

class BrokenStack {
    let items = Array<Int64>(4, { i => i })

    func popAt(v: Int64): Int64 {
        return items[v]
    }
}

main() {
    let bs = scenario("broken_stack").mode(PCT).iterations(50)
        .withState { => BrokenStack() }
        .actor { s => s.popAt(-1) }
        .actor { s => s.popAt(0) }
        .build().run()
    println("bs_passed=${bs.passed}")
    if (!bs.passed) {
        println(bs.report().toString())
    }
}
