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
// ASSERT: scan PASS_D01_COPY_BRIDGE

// TC-LMSPEC-D-01: Copyable bridging — every mode combination of a Copyable struct assigns freely
// Intent: Pin that for a Copyable struct, local! to ~local, ~local to local!, and local? to local! assignments all compile and keep value semantics, and that a mixed-mode tuple of Copyable elements infers then converts to local!; rejection of any direction or a lost value turns the case red.
// Steps:
//   1. Declare: struct S <: Copyable with ~local/local! dual ctors; assertion by reading back x after every bridging copy (each local!-born copy yields x==2).
//   2. Trigger: b: S @ ~local = a, c: S @ local! = b, e: S @ local? = a, g: S @ local! = e, p: (S, S) @ local! = (a, b).
//   3. Assert: scan PASS_D01_COPY_BRIDGE; scan "2 2 2 2 2"; sum r must be 10 else FAIL_D01 prints.

struct S <: Copyable {
    var x: Int64
    let y: Bool
    init(this @ ~local) { this.x = 1; this.y = true }
    init(this @ local!) { exclave { this.x = 2; this.y = false } }
}

func f(): Int64 {
    let a: S @ local! = S() @ local!
    let b: S @ ~local = a      // S is Copyable: a local! value assigns to ~local
    let c: S @ local! = b      // ~local upgrades through local? and downcasts to local!
    let e: S @ local? = a      // submode: local! <: local?
    let g: S @ local! = e      // local? downcasts to local! with no runtime cost
    let p: (S, S) @ local! = (a, b)   // the tuple infers local?, then converts to local! because S is Copyable
    println("PASS_D01_COPY_BRIDGE")
    println("${b.x} ${c.x} ${g.x} ${p[0].x} ${p[1].x}")
    return b.x + c.x + g.x + p[0].x + p[1].x
}

main(): Int64 {
    let r = f()
    if (r != 10) { println("FAIL_D01 r=${r}") }
    0
}

/* SCAN
PASS_D01_COPY_BRIDGE
2 2 2 2 2
*/
