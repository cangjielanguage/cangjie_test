// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %n.%suffix
// EXEC-PIPE-0: %run %run_opt %n.%suffix | compare %f
// ASSERT: scan-1 struct T
// ASSERT: scan-3 class T
// ASSERT: scan-1 arr Array
// ASSERT: scan-not Base
// ASSERT: scan-not arr T

open class Base {}

class Sub <: Base {}

struct S<T> where T <: Base {
    init(_: T) {
        println("struct T")
    }

    init(_: Base) {
        println("struct Base")
    }
}

class C<T> where T <: Base {
    init(_: T) {
        println("class T")
    }

    init(_: Base) {
        println("class Base")
    }
}

class Arr<T> {
    init(_: T) {
        println("arr T")
    }

    init(_: Array<T>) {
        println("arr Array")
    }
}

type Alias<T> = C<T>

type FixedAlias = C<Sub>

func make<X>(x: X): Unit where X <: Base {
    let _ = C<X>(x)
}

main() {
    let _ = S<Sub>(Sub())
    let _ = Alias<Sub>(Sub())
    let _ = FixedAlias(Sub())
    let _ = Arr<Sub>([Sub()])
    make<Sub>(Sub())
    0
}
