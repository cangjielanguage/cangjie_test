// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for more information.

// EXEC: %compiler %cmp_opt %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan true\nfalse\nfalse\ntrue\nfalse\ntrue\nfalse\n

interface I {}

interface J<X> {}

class M1 <: J<Int64> {}

class N1 {}

class Box1<T> {}

extend<T, U> Box1<(T, U)> <: I where U <: J<T> {}

class Box2<T> {}

extend<T, U, V> Box2<(T, U, V)> <: I where U <: J<T> {}

class Box3<T> {}

extend<T, U> Box3<((T, U), T)> <: I where U <: J<T> {}

main() {
    let twoArgs: Any = Box1<(Int64, M1)>()
    let threeArgs: Any = Box1<(Int64, M1, M1)>()
    let wrongBound: Any = Box1<(Int64, Int64)>()
    let declaredThree: Any = Box2<(Int64, M1, N1)>()
    let fewerArgs: Any = Box2<(Int64, M1)>()
    let nestedTuple: Any = Box3<((Int64, M1), Int64)>()
    let nestedTupleArity: Any = Box3<((Int64, M1, M1), Int64)>()
    println("${twoArgs is I}")
    println("${threeArgs is I}")
    println("${wrongBound is I}")
    println("${declaredThree is I}")
    println("${fewerArgs is I}")
    println("${nestedTuple is I}")
    println("${nestedTupleArity is I}")
}
