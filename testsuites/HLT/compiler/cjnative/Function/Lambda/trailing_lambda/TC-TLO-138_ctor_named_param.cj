/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 2 30 20 7 9 12 -1 109 18

// TC-TLO-138: Ctor path × named params × trailing
// Intent: Pin named-param × trailing on ctor paths in full — ctor call, this/super delegation; named args + trailing, named reorder + trailing (delegation and call sites), named default × trailing three forms. Trailing still unconditionally binds the LAST param — declaration order must put the function-type param last, and reorder lives only among named args at the call site. Any form failing to compile or mis-resolving fails the case.
// Steps:
//   1. Declare: B/D and C with named init(a!: Int64, fn!: ?F) (delegation endpoint f(a)); E with 3-param init(a!, b!, fn!) for delegation reorder; G/G2 for ctor calls (G2 declared b, a, fn); H with named default init(fn!: ?F = None), endpoint f(9).
//   2. Trigger: ctor named C(a: 1) { i => i * 2 } (expect 2) and G(a: 3) { i => i * 3 } (expect 9); ctor reordered G2(a: 1, b: 2) { i => i * 4 } (expect 12); delegation named this(a: 2) { i => i * 10 } (expect 20), super(a: 3) { i => i * 10 } (expect 30), delegation reordered this(b: 4, a: 2) { i => i + 1 } (expect 7); named default H() (expect -1), H { i => i + 100 } (expect 109), H(fn: { i => i * 2 }) (expect 18).
//   3. Assert: scan "2 30 20 7 9 12 -1 109 18" — named params do not change trailing binding or wrapping.

open class B {
    let v: Int64
    init(a!: Int64, fn!: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(a) } else { -1 }
    }
}
class D <: B {
    init() {
        super(a: 3) { i => i * 10 }
    }
}
class C {
    let v: Int64
    init(a!: Int64, fn!: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(a) } else { -1 }
    }
    init() {
        this(a: 2) { i => i * 10 }
    }
}
class E {
    let v: Int64
    init(a!: Int64, b!: Int64, fn!: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(a + b) } else { -1 }
    }
    init() {
        this(b: 4, a: 2) { i => i + 1 }
    }
}
class G {
    let v: Int64
    init(a!: Int64, fn!: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(a) } else { -1 }
    }
}
class G2 {
    let v: Int64
    init(b!: Int64, a!: Int64, fn!: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(a + b) } else { -1 }
    }
}
class H {
    let v: Int64
    init(fn!: ?(Int64)->Int64 = None) {
        v = if (let Some(f) <- fn) { f(9) } else { -1 }
    }
}
main() {
    let c = C(a: 1) { i => i * 2 }
    let g = G(a: 3) { i => i * 3 }
    let g2 = G2(a: 1, b: 2) { i => i * 4 }
    let h1 = H()
    let h2 = H { i => i + 100 }
    let h3 = H(fn: { i => i * 2 })
    println("${c.v} ${D().v} ${C().v} ${E().v} ${g.v} ${g2.v} ${h1.v} ${h2.v} ${h3.v}")
}
