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
// ASSERT: scan 20 30 5 14 8 70

// TC-TLO-106: this()/super() ctor calls × F and ?F, incl. the no-paren family
// Intent: Pin that ctor delegation calls (this/super) take trailing lambdas the same way as ordinary calls — plain F and ?F both usable; the no-paren family (this/super directly followed by braces; ctor no-paren/empty-paren + trailing) equally usable, with overload resolution per lambda shape. Any form failing to compile or callback not run fails the case.
// Steps:
//   1. Declare: B/D via super(3) { i => i * 10 } (?F, with-arg parens), C via this(2) { i => i * 10 } (?F, with-arg parens), E via this(4) { i => i + 1 } (plain F, with-arg parens); callbacks write fields.
//   2. Declare: open class N with three overloads (2-arg ?F endpoint f(a); 1-arg ?(Int64)->Int64 endpoint f(7); 1-arg ?()->Int64) — the ?()->Int64 body calls this { i => i * 10 } (no-paren this, resolves to the ?(Int64)->Int64 overload by 1-param lambda); M <: N init via super { => 3 } (no-paren super, resolves to ?()->Int64 by 0-param lambda).
//   3. Trigger: N { i => i * 2 } (ctor no-paren + trailing -> 1-arg version, expect 14), N() { i => i + 1 } (ctor empty-paren + trailing, expect 8); print C().v, D().v, E().v, g1.v, g2.v, M().v.
//   4. Assert: scan "20 30 5 14 8 70" — every form runs its callback and resolves correctly.

open class B {
    let v: Int64
    init(a: Int64, fn: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(a) } else { -1 }
    }
}
class D <: B {
    init() {
        super(3) { i => i * 10 }
    }
}
class C {
    let v: Int64
    init(a: Int64, fn: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(a) } else { -1 }
    }
    init() {
        this(2) { i => i * 10 }
    }
}
class E {
    let v: Int64
    init(a: Int64, fn: (Int64)->Int64) {
        v = fn(a)
    }
    init() {
        this(4) { i => i + 1 }
    }
}
open class N {
    let v: Int64
    init(a: Int64, fn: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(a) } else { -1 }
    }
    init(fn: ?(Int64)->Int64) {
        v = if (let Some(f) <- fn) { f(7) } else { -1 }
    }
    init(fn: ?()->Int64) {
        this { i => i * 10 }
    }
}
class M <: N {
    init() {
        super { => 3 }
    }
}
main() {
    let g1 = N { i => i * 2 }
    let g2 = N() { i => i + 1 }
    println("${C().v} ${D().v} ${E().v} ${g1.v} ${g2.v} ${M().v}")
}
