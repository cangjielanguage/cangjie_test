/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan do not match the constraint

// neg-LMSPEC-D-06: Instantiating a Copyable generic with a non-Copyable argument is rejected
// Intent: Pin that SG<T1, T2> <: Copyable requires every type argument to satisfy its where bound — SG<Int64, KC> with KC a class fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: struct SG<T1, T2> <: Copyable where T1 <: Copyable, T2 <: Copyable.
//   2. Trigger: let sg: SG<Int64, KC> = SG(1, KC()).
//   3. Assert: compile must fail, scan "do not match the constraint".

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
}

struct SG<T1, T2> <: Copyable where T1 <: Copyable, T2 <: Copyable {
    var x: T1
    var y: T2
    init(x: T1, y: T2) { this.x = x; this.y = y }
}

main(): Int64 {
    let sg: SG<Int64, KC> = SG(1, KC())   // KC does not satisfy T2 <: Copyable
    0
}
