// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for more information.

// EXEC: %compiler %cmp_opt %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan true\nfalse\nfalse\nfalse\ntrue\nfalse\n

interface I {}

interface J<X> {}

class M1 <: J<Int64> {}

class Box1<T> {}

extend<T, U> Box1<(T) -> U> <: I where U <: J<T> {}

class Box2<T> {}

extend<T, U, V> Box2<(T, U) -> V> <: I where V <: J<T> {}

main() {
    let oneParam: Any = Box1<(Int64) -> M1>()
    let moreParams: Any = Box1<(Int64, Int64) -> M1>()
    let fewerParams: Any = Box1<() -> M1>()
    let manyParams: Any = Box1<(Int64, Int64, Int64) -> M1>()
    let twoParams: Any = Box2<(Int64, String) -> M1>()
    let twoParamsMismatch: Any = Box2<(Int64) -> M1>()
    println("${oneParam is I}")
    println("${moreParams is I}")
    println("${fewerParams is I}")
    println("${manyParams is I}")
    println("${twoParams is I}")
    println("${twoParamsMismatch is I}")
}
