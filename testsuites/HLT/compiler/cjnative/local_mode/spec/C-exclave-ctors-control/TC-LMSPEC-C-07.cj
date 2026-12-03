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
// ASSERT: scan PASS-C07-A
// ASSERT: scan PASS-C07-B
// ASSERT: scan PASS-C07-C
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-07: The this-mode accessibility matrix — every submode-legal receiver/method pairing compiles
// Intent: Pin that a call is accessible when the receiver's mode is a submode of the method's this mode: ~local receivers call local? methods and default (this @ ~local) methods, local! receivers call local? and local! methods, and a local? receiver calls a local? method; any legal pairing rejected turns the case red.
// Steps:
//   1. Declare: class C with f(this @ local?, s), g(this @ local!), h() default; assertion by executing each pairing and printing per-face markers.
//   2. Trigger: c0: C @~local calls f and h; c2: C @local! calls f and g; c1: C @local? = c0 calls f.
//   3. Assert: scan PASS-C07-A, PASS-C07-B, PASS-C07-C; scan-not FAIL.

class C {
    init(this @ ~local) {}
    init(this @ local!) { exclave { println("c-bang") } }
    func f(this @ local?, s: String): Unit { println("F-QUEST:${s}") }
    func g(this @ local!): Unit { println("G-BANG") }
    func h(): Unit { println("H-PLAIN") }
}

main(): Int64 {
    let c0: C @~local = C()
    c0.f("q-from-tilde")
    c0.h()
    println("PASS-C07-A")
    let c2: C @local! = C() @ local!
    c2.f("q-from-bang")
    c2.g()
    println("PASS-C07-B")
    let c1: C @local? = c0
    c1.f("q-from-quest")
    println("PASS-C07-C")
    return 0
}
