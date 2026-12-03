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
// ASSERT: scan PASS-C17-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-17: break/continue whose loops live inside the same exclave block work normally
// Intent: Pin that when the associated loop is inside the same exclave block, continue skips an iteration and break terminates the loop, with the loop's result value provable from a counter; rejection of the same-block binding or drifted jump semantics turn the case red.
// Steps:
//   1. Declare: jumpInside(a: W @local!) with a while loop inside exclave (continue at i==2, break at i==5) writing the total to a.n; assertion by the field read-back.
//   2. Trigger: jumpInside on a local! W instance.
//   3. Assert: scan PASS-C17-A; scan-not FAIL — a.n==3 (iterations i=1,3,4).

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local!) { exclave { this.n = 0 } }
    func setN(this @ local!, v: Int64 @local!): Unit { n = v }
}

func jumpInside(a: W @local!): Unit {
    exclave {
        var total: Int64 = 0
        var i: Int64 = 0
        while (i < 10) {
            i = i + 1
            if (i == 2) { continue }
            if (i == 5) { break }
            total = total + 1
        }
        a.setN(total)
    }
}

main(): Int64 {
    let a: W @local! = W() @ local!
    jumpInside(a)
    if (a.n == 3) {
        println("PASS-C17-A")
        return 0
    }
    println("FAIL-C17-A n=${a.n}")
    return 1
}
