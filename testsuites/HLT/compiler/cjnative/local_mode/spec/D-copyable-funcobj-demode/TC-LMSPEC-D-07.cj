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
// ASSERT: scan PASS_D07_FUNOBJ_MODES

// TC-LMSPEC-D-07: A function object's mode is its capture mode; function names are first-class modal objects
// Intent: Pin that a lambda capturing only ~local values may be annotated @ ~local, a lambda capturing a local? variable is annotated @ local? (not @ ~local), and a top-level function name works as a first-class function object with the default or explicit ~local annotation; any form rejected or wrong value turns the case red.
// Steps:
//   1. Declare: KC dual-mode, top-level topf(); assertion by summing all four call results.
//   2. Trigger: f1: (() -> Int64 @ ~local) @ ~local = { => y.id }, h: (() -> Int64) @ local? = { => c.id }, g: () -> Int64 = topf, gh: (() -> Int64) @ ~local = topf.
//   3. Assert: scan PASS_D07_FUNOBJ_MODES; sum r must be 203 (1+1+100+1) else FAIL_D07 prints.

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
    init(this @ local!) { exclave { this.id = 2 } }
}

func topf(): Int64 { 100 }

func f(): Int64 {
    let y: KC @ ~local = KC()
    let f1: (() -> Int64 @ ~local) @ ~local = { => y.id }   // captures only ~local, so the object may be @ ~local
    let c: KC @ local? = KC() @ local!
    let h: (() -> Int64) @ local? = { => c.id }             // captures a local? variable, so the object is @ local?
    let g: () -> Int64 = topf                                // function name as a first-class function object
    let gh: (() -> Int64) @ ~local = topf
    println("PASS_D07_FUNOBJ_MODES")
    return f1() + h() + g() + gh()
}

main(): Int64 {
    let r = f()
    if (r != 203) { println("FAIL_D07 r=${r}") }
    0
}

/* SCAN
PASS_D07_FUNOBJ_MODES
*/
