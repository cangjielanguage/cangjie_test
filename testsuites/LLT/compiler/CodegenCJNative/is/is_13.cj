// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan false\nfalse\nfalse\ntrue\ntrue\ntrue\nfalse\n

interface I<T> {}

interface J<T> {}

class D<T1, T2> {}

extend<W> D<W, W> <: I<W> {}

class E<T1, T2> {}

extend<A, B> E<B, A> <: J<A> {}

main() {
    let d: Any = D<Int64, Bool>()
    println(d is I<Int64>)
    println((d as I<Int64>).isSome())
    println(d is I<Bool>)
    let ok: Any = D<Int64, Int64>()
    println(ok is I<Int64>)
    println((ok as I<Int64>).isSome())
    let e: Any = E<Int64, Bool>()
    println(e is J<Bool>)
    println(e is J<Int64>)
}
