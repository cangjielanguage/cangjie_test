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
// ASSERT: scan LMSPEC-A-07-PASS
// ASSERT: scan-not LMSPEC-A-07-FAIL

// TC-LMSPEC-A-07: Submode polymorphism — local! and ~local values flow into local? positions, literals take any mode from context
// Intent: Pin that T @ local? is the supertype of both T @ local! and T @ ~local: a local! instance and a ~local instance both bind to a local? variable and pass to a local? parameter, and bare literals bind under all three annotations; rejection of any direction or a wrong value turns the case red.
// Steps:
//   1. Declare: class NC with ~local and local! ctors, g(p: NC @ local?): Int64; assertion by equality over bindings and call results.
//   2. Trigger: w1: NC @ local? = xi (xi: NC @ local!), w2: NC @ local? = z (z: NC @ ~local), g(xi) and g(z) each expecting 0, literals "bang"/"quest"/"tilde" under local!/local?/~local.
//   3. Assert: scan LMSPEC-A-07-PASS; scan-not LMSPEC-A-07-FAIL — w1.v, w2.v, r1, r2 all 0 and s1/s2/s3 equal their literals.

class NC {
    var v: Int64 = 0
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
func g(p: NC @ local?): Int64 { p.v }
func f() {
    let xi: NC @ local! = NC() @local!
    let z: NC @ ~local = NC()
    let w1: NC @ local? = xi
    let w2: NC @ local? = z
    let r1 = g(xi)
    let r2 = g(z)
    let s1: String @ local! = "bang"
    let s2: String @ local? = "quest"
    let s3: String @ ~local = "tilde"
    let ok = w1.v == 0 && w2.v == 0 && r1 == 0 && r2 == 0 && s1 == "bang" && s2 == "quest" && s3 == "tilde"
    if (ok) {
        println("LMSPEC-A-07-PASS")
    } else {
        println("LMSPEC-A-07-FAIL")
    }
}
main(): Int64 { f(); 0 }
