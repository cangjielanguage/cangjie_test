// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan true\nfalse\nfalse\ntrue\n

interface I {}

interface J<T> {}

class Box<U> {}

open class A<X, Y> {}

extend<T, U> A<Box<T>, Box<U>> <: I where T <: J<U> {}

open class B<X, Y> {}

extend<T, U> B<Box<T>, Box<Box<U>>> <: I where T <: J<U> {}

class M1 <: J<Int64> {}

main() {
    let a: Any = A<Box<M1>, Box<Int64>>()
    println(a is I)
    let b: Any = A<Box<M1>, Int64>()
    println(b is I)
    let c: Any = B<Box<M1>, Box<Int64>>()
    println(c is I)
    let d: Any = B<Box<M1>, Box<Box<Int64>>>()
    println(d is I)
}
