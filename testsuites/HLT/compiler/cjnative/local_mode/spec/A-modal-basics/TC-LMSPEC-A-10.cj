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
// ASSERT: scan LMSPEC-A-10-PASS
// ASSERT: scan-not LMSPEC-A-10-FAIL

// TC-LMSPEC-A-10: Region rules — the full legal face of modal assignment and return
// Intent: Pin that local! to local! assignment is legal, that a local? slot accepts both a local! and a ~local value, that a ~local global accepts a fresh ~local value, that a ~local return is satisfiable, and that an internal local! tuple element consumed at a local? slot works because the element mode follows the container; rejection of any face or a wrong value turns the case red.
// Steps:
//   1. Declare: class NC dual-mode, global G: NC @ ~local, mk() returning ~local, f() exercising the assignments; assertion by equality over results.
//   2. Trigger: y = x (both NC @ local!), w: NC @ local? = x then w = NC(), G = NC(), t: (NC, Int64) @ local! = (x, 1), e0: NC @ local? = t[0].
//   3. Assert: scan LMSPEC-A-10-PASS; scan-not LMSPEC-A-10-FAIL — y.v, w.v, G.v, e0.v all 0 and mk()'s r.v == 0.

class NC {
    var v: Int64 = 0
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
var G: NC @ ~local = NC()
func mk(): NC @ ~local {
    let z: NC @ ~local = NC()
    return z
}
func f(): Bool {
    let x: NC @ local! = NC() @local!
    var y: NC @ local! = NC() @local!
    y = x
    var w: NC @ local? = x
    w = NC()
    G = NC()
    let t: (NC, Int64) @ local! = (x, 1)
    let e0: NC @ local? = t[0]
    return y.v == 0 && w.v == 0 && G.v == 0 && e0.v == 0
}
main(): Int64 {
    let ok1 = f()
    let r = mk()
    let ok2 = r.v == 0
    if (ok1 && ok2) {
        println("LMSPEC-A-10-PASS")
    } else {
        println("LMSPEC-A-10-FAIL")
    }
    0
}
