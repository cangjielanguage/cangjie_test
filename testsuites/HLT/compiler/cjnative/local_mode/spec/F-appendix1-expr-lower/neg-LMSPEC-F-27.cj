/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected 'Struct-S @local!', found 'Struct-S'

// neg-LMSPEC-F-27: Arithmetic on a non-Copyable type yields ~local and is rejected at an @local! slot
// Intent: The arithmetic result mode follows the operator declaration's return type (S, ~local for non-Copyable), so let c: S @local! = a + b must be rejected. A regression that modes the result with the operands turns this case red.
// Steps:
//   1. Declare: arithmetic result typing against an @local! slot.
//   2. Trigger: a = S(1); b = S(2); let c: S @local! = a + b.
//   3. Assert: compile-time rejection anchored on `expected 'Struct-S @local!', found 'Struct-S'` (compile stage).

struct S {
    let v: Int64
    init(v: Int64) { this.v = v }
    operator func +(o: S): S { return S(this.v + o.v) }
}
main(): Int64 {
    let a = S(1)
    let b = S(2)
    let c: S @local! = a + b
    println("${c.v}")
    0
}

