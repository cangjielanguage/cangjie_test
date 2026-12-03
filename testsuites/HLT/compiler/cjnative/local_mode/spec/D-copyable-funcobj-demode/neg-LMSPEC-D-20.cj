/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-KC @local!'

// neg-LMSPEC-D-20: Assigning a local! right-hand side to a struct's demode field is rejected
// Intent: Pin that the demode write rule holds on the struct face as on the class face — a demode field requires a ~local right-hand side, so s.c = KC(1) @ local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: struct SH with demode var c, s: SH @ ~local = SH(g).
//   2. Trigger: s.c = KC(1) @ local!.
//   3. Assert: compile must fail, scan "found 'Class-KC @local!'".

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

struct SH {
    demode var c: KC
    init(this @ ~local, g: KC @ ~local) { this.c = g }
}

func f(g: KC @ ~local): Int64 {
    let s: SH @ ~local = SH(g)
    s.c = KC(1) @ local!   // a demode field requires a ~local right-hand side
    s.c.id
}

main(): Int64 { 0 }
