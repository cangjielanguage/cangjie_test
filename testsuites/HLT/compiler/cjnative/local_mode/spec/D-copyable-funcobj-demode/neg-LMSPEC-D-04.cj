/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan unsupported type

// neg-LMSPEC-D-04: A VArray over a non-Copyable element type is rejected
// Intent: Pin that VArray<T, $N> is only Copyable when T is, and a VArray element holding a class reference is rejected at declaration; acceptance turns this case red.
// Steps:
//   1. Declare: struct NS holding a KC field, v: VArray<NS, $2> @ ~local = [NS(g), NS(g)].
//   2. Trigger: the VArray construction itself, compiled.
//   3. Assert: compile must fail, scan "unsupported type".

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
}

struct NS {
    let k: KC
    init(this @ ~local, k: KC) { this.k = k }
}

main(): Int64 {
    let g = KC()
    let v: VArray<NS, $2> @ ~local = [NS(g), NS(g)]
    println(v[0].k.id)
    0
}
