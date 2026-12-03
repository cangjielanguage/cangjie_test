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
// ASSERT: scan LMSPEC-A-05-PASS
// ASSERT: scan-not LMSPEC-A-05-FAIL

// TC-LMSPEC-A-05: Modal parameter and return annotations across function-declaration positions
// Intent: Pin that a class init and member function, an operator function, a nested function, a lambda parameter, a top-level function, and main's parameter may all carry modal annotations while every call computes its correct value; rejection of any position or a wrong call result turns the case red.
// Steps:
//   1. Declare: K with init(this @ ~local, n: Int64 @ ~local) and m(x: Int64 @ ~local): Int64 @ ~local; P with operator + on modal receivers; top(x: Int64 @ ~local); main(args: Array<String> @ ~local) containing a nested function and a modal lambda; assertion by comparing call results.
//   2. Trigger: K(3).m(1) expecting 4, P(1)+P(2) expecting v==3, top(4) expecting 8, nested(1) expecting 2, lg("abc") expecting 3.
//   3. Assert: scan LMSPEC-A-05-PASS; scan-not LMSPEC-A-05-FAIL — all five call results match.

class K {
    var n: Int64
    init(this @ ~local, n: Int64 @ ~local) { this.n = n }
    func m(x: Int64 @ ~local): Int64 @ ~local { x + this.n }
}

struct P {
    var v: Int64
    init(v: Int64) { this.v = v }
    operator func + (this @ ~local, other: P @ ~local): P @ ~local {
        P(this.v + other.v)
    }
}

func top(x: Int64 @ ~local): Int64 @ ~local { x * 2 }

main(args: Array<String> @ ~local): Int64 {
    func nested(x: Int64 @ ~local): Int64 @ ~local { x + 1 }
    let lg = { s: String @ local? => s.size }
    let k = K(3)
    let p = P(1) + P(2)
    let ok = top(4) == 8 && k.m(1) == 4 && nested(1) == 2 && p.v == 3 && lg("abc") == 3
    if (ok) {
        println("LMSPEC-A-05-PASS")
    } else {
        println("LMSPEC-A-05-FAIL")
    }
    0
}
