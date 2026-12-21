// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt_chir2hlir %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan var=7
// ASSERT: scan extend=8
// ASSERT: scan local=2

class Box<T> {
    static let c: Int64 = 7
    func read(): CFunc<() -> Int64> {
        { => c }
    }
}

class Base<T> {
    static func s(x: Int64): Int64 { x + 1 }
}

extend Base<Int64> {
    func make(): CFunc<(Int64) -> Int64> {
        { x: Int64 => s(x) }
    }
}

class Foo {
    static func outer(x: Int64): Int64 {
        let f: CFunc<(Int64) -> Int64> = { v: Int64 =>
            func helper(y: Int64): Int64 { y + 1 }
            helper(v)
        }
        unsafe { f(1) } + x
    }
}

main(): Int64 {
    let b = Box<Int64>()
    let rf = b.read()
    unsafe { println("var=${rf()}") }
    let base = Base<Int64>()
    let ef = base.make()
    unsafe { println("extend=${ef(7)}") }
    println("local=${Foo.outer(0)}")
    0
}
