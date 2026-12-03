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
// ASSERT: scan LMSPEC-A-09-PASS
// ASSERT: scan-not LMSPEC-A-09-FAIL

// TC-LMSPEC-A-09: Modes are deep — instance member and enum associated-value modes follow the owning instance
// Intent: Pin that reading p.x from a local! instance yields a local!-mode value and p.x.y the same one level deeper, that enum construction under local! infects the enum value so pattern-bound associated values carry it too, and that every deeply-derived value is consumable at a local? position; rejection or a wrong value turns the case red.
// Steps:
//   1. Declare: NC/NC2/NC3 chain with dual-mode ctors, enum E with an NC2 associated value, readers taking NC2 @ local? and NC2 @ local!; assertion by equality over derived values.
//   2. Trigger: a1: NC2 @ local? = p.x and a3: NC3 @ local? = p.x.y (p: NC @ local!), enumDepth(e1) and readBang on the matched binding each expecting 9, qi: NC2 @ local! = ci.x.
//   3. Assert: scan LMSPEC-A-09-PASS; scan-not LMSPEC-A-09-FAIL — a1.y.n3==9, a3.n3==9, r==9, rb==9, qi.y.n3==9.

class NC3 {
    var n3: Int64 = 9
    init(this @ ~local) {}
    init(this @ local!) { exclave { super() } }
}
class NC2 {
    var y: NC3
    init(this @ ~local) { this.y = NC3() }
    init(this @ local!) { exclave { super(); this.y = NC3() } }
}
class NC {
    var x: NC2
    init(this @ ~local) { this.x = NC2() }
    init(this @ local!) { exclave { super(); this.x = NC2() } }
}
enum E {
    A(NC2) | B
}
func readN(cc: NC2 @ local?): Int64 { cc.y.n3 }
func readBang(cc: NC2 @ local!): Int64 { cc.y.n3 }
func enumDepth(e: E @ local!): Int64 {
    match(e) {
        case A(cc) => readN(cc)
        case B => 0
    }
}
func f(p: NC @ local!) {
    let a1: NC2 @ local? = p.x
    let a3: NC3 @ local? = p.x.y
    let ok = a1.y.n3 == 9 && a3.n3 == 9
    let e1: E @ local! = E.A(NC2() @local!)
    let r = enumDepth(e1)
    let rb = match(e1) {
        case A(cc) => readBang(cc)
        case B => 0
    }
    let ci: NC @ local! = NC() @local!
    let qi: NC2 @ local! = ci.x
    if (ok && r == 9 && rb == 9 && qi.y.n3 == 9) {
        println("LMSPEC-A-09-PASS")
    } else {
        println("LMSPEC-A-09-FAIL")
    }
}
main(): Int64 {
    let c: NC @ local! = NC() @local!
    f(c)
    0
}
