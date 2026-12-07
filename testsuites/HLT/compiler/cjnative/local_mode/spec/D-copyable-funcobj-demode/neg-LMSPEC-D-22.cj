/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan unexpected modifier 'demode'

// neg-LMSPEC-D-22: The demode modifier on a top-level variable declaration is rejected
// Spec: local_mode.md "demode Keyword" — any instance member variable declaration can be modified by demode; demode is an instance member modifier, so a declaration outside a type body must not take it.
// Intent: Pin that demode on a top-level global variable declaration fails to compile; the modifier is legal only on instance member variables declared inside a type body. If the top-level position starts accepting demode the ~local-always guarantee for globals loses its enforcement and this case turns red.
// Steps:
//   1. Declare: class B with an Int64 member, plus a top-level variable declaration carrying demode.
//   2. Trigger: demode var g: B = B() at top level, read from main.
//   3. Assert: compile must fail, scan "unexpected modifier 'demode'".

class B {
    var v: Int64 = 0
}

demode var g: B = B()

main(): Int64 {
    println(g.v)
    0
}
