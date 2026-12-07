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
// ASSERT: scan PASS_D18_STRUCT_DEMODE

// TC-LMSPEC-D-18: The demode member rule holds on structs — read always ~local on any receiver, write unrestricted by the receiver
// Intent: Pin that a struct's demode field reads as KC @ ~local from local! and local? receivers, accepts writes through both receivers, and a non-demode field inherits the instance mode — the struct face matches the class face; rejection of any face turns the case red.
// Steps:
//   1. Declare: struct SH with demode var c and var plain, dual ctors; assertion by annotated reads and both writes.
//   2. Trigger: w: KC @ ~local = s.c, w2: KC @ ~local = s2.c (s2: SH @ local?), s.c = g, s2.c = g.
//   3. Assert: scan PASS_D18_STRUCT_DEMODE; sum r must be 86 else FAIL_D18 prints.

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

struct SH {
    demode var c: KC
    var plain: KC
    init(this @ ~local, g: KC @ ~local) { this.c = g; this.plain = KC(1) }
    init(this @ local!, g: KC @ ~local) { exclave { this.c = g; this.plain = KC(2) @ local! } }
}

func f(g: KC @ ~local): Int64 {
    var s: SH @ local! = SH(g) @ local!
    let w: KC @ ~local = s.c         // demode: always ~local
    var s2: SH @ local? = s
    let w2: KC @ ~local = s2.c       // local? receiver: still always ~local
    s.c = g                          // demode write through a local! receiver
    s2.c = g                         // demode write through a local? receiver
    println("PASS_D18_STRUCT_DEMODE")
    return w.id + w2.id + s.plain.id
}

main(): Int64 {
    let g = KC(42)
    let r = f(g)
    if (r != 86) { println("FAIL_D18 r=${r}") }
    0
}

/* SCAN
PASS_D18_STRUCT_DEMODE
*/
