/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot assign to member of @local? value of non copy type outside its constructor and finalizer

// neg-LMSPEC-F-18: A @local? VArray of non-Copyable elements rejects element assignment
// Intent: For arr @ local? with non-Copyable T, arr[n] = e is disallowed outright outside the constructor and finalizer, whatever the right-hand side. A regression that accepts the element write turns this case red.
// Steps:
//   1. Declare: the @local? non-Copyable array element write ban.
//   2. Trigger: w: W @local? = W([B(), B()]); b = B(); w.arr[0] = b.
//   3. Assert: compile-time rejection anchored on `cannot assign to member of @local? value of non copy type outside its constructor and finalizer` (compile stage).

struct B { var v: Int64 = 0 }
class W {
    var arr: VArray<B, $2>
    init(this @local?, a: VArray<B, $2>) { exclave { this.arr = a } }
}
main(): Int64 {
    let w: W @local? = W([B(), B()])
    let b = B()
    w.arr[0] = b
    println("NOPE")
    0
}

