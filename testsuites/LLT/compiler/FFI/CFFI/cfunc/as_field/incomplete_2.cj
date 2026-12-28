// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan default impl in A, a.n = 0
// ASSERT: scan f in main(), a.n = 1
// ASSERT: scan foo(), a.n = 2

var cnt = 0

@C
struct A {
    var n = 0
    var f: CFunc<() -> A> = { =>
        var a = A()
        a.n = cnt
        cnt++
        println("default impl in A, a.n = ${a.n}")
        return a
    }
}

@C
func foo(): A {
    var a = A()
    a.n = cnt
    cnt++
    println("foo(), a.n = ${a.n}")
    return a
}

unsafe main() {
    var a = A()
    a = a.f()

    var f: CFunc<() -> A> = { =>
        var a = A()
        a.n = cnt
        cnt++
        println("f in main(), a.n = ${a.n}")
        return a
    }
    a.f = f
    a = a.f()

    a.f = foo
    a = a.f()
    0
}
