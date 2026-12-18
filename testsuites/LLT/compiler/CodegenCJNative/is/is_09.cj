// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan true\nfalse\ntrue\nfalse\ntrue\nfalse\ntrue\nfalse\ntrue\nfalse\ntrue\nfalse\ntrue\nfalse\n

interface I {}

interface J<X> {}

class M1 <: J<Int64> {}

class N1 {}

class BoxA<T> {}

extend<T, U> BoxA<(T) -> U> <: I where U <: J<T> {}

class BoxB<T> {}

extend<T, U> BoxB<(T) -> U> <: I where U <: ToString {}

class BoxC<T> {}

extend<U> BoxC<() -> U> <: I where U <: ToString {}

class BoxD<T> {}

extend<T, U> BoxD<(T, U)> <: I where U <: J<T> {}

class BoxE<T> {}

extend<T> BoxE<(T) -> T> <: I {}

class BoxF<T> {}

extend<T, U> BoxF<(T) -> U> <: I where T <: ToString {}

class BoxG<T> {}

extend<T, U, V> BoxG<(T) -> ((U) -> V)> <: I where V <: J<T> {}

main() {
    let a1: Any = BoxA<(Int64) -> M1>()
    println(a1 is I)
    let a2: Any = BoxA<(Int64) -> Int64>()
    println(a2 is I)
    let b1: Any = BoxB<(Int64) -> String>()
    println(b1 is I)
    let b2: Any = BoxB<(Int64) -> N1>()
    println(b2 is I)
    let c1: Any = BoxC<() -> Int64>()
    println(c1 is I)
    let c2: Any = BoxC<() -> N1>()
    println(c2 is I)
    let d1: Any = BoxD<(Int64, M1)>()
    println(d1 is I)
    let d2: Any = BoxD<(Int64, Int64)>()
    println(d2 is I)
    let e1: Any = BoxE<(Int64) -> Int64>()
    println(e1 is I)
    let e2: Any = BoxE<(Int64) -> String>()
    println(e2 is I)
    let f1: Any = BoxF<(String) -> N1>()
    println(f1 is I)
    let f2: Any = BoxF<(N1) -> N1>()
    println(f2 is I)
    let g1: Any = BoxG<(Int64) -> ((String) -> M1)>()
    println(g1 is I)
    let g2: Any = BoxG<(Int64) -> ((String) -> Int64)>()
    println(g2 is I)
}
