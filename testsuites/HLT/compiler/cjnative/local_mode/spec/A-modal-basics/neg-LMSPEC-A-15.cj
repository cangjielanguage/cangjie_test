/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected ';' or '<NL>'

// neg-LMSPEC-A-15: The unique! spelling of the non-local unique axis is rejected
// Spec: local_mode.md "Mode Axis & Degrees" — there are three mode axes (local, unique, immutable), each mode is one of ~a, a!, a?, and only the local axis is implemented, so a mode of the unique axis must not parse.
// Intent: Pin that annotating a type with the unique! mode of the unique axis fails at the parse stage, closing the non-local axis degree matrix on the bang degree. If the parser starts swallowing unique! spellings the constructor demand written with it would be silently mis-read and this case turns red.
// Steps:
//   1. Declare: class C with an Int64 member and an implicit ~local constructor.
//   2. Trigger: let c: C @ unique! = C() inside main.
//   3. Assert: compile must fail, scan "expected ';' or '<NL>'".

class C {
    var v: Int64 = 0
}

main(): Int64 {
    let c: C @ unique! = C()
    println(c.v)
    0
}
