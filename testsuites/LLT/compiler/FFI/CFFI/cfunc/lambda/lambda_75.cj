// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan r=21,1

open class Base {
    static func wrap(f: CFunc<() -> Int64>): Int64 {
        unsafe { f() }
    }
}

class Box<T> <: Base {
    static var c: Int64 = 10

    func makeParenAll(): CFunc<(Int64) -> Int64> {
        ({ x: Int64 =>
            func addOne(v: Int64): Int64 { v + 1 }
            let localRef: (Int64) -> Int64 = (addOne)
            let nested = ({ a: Int64 => a + (Box<T>.c) })
            nested(localRef(x))
        })
    }

    static func makeParenWrapped(): CFunc<() -> Int64> {
        ({ =>
            wrap(({ => func id<U>(x: U): U { x }; id(1) }))
        })
    }
}

main(): Int64 {
    let b = Box<Int64>()
    let f1 = b.makeParenAll()
    let f2 = Box<Int64>.makeParenWrapped()
    let v1 = unsafe { f1(10) }
    let v2 = unsafe { f2() }
    println("r=${v1},${v2}")
    if (v1 != 21) {
        return 1
    }
    if (v2 != 1) {
        return 1
    }
    0
}
