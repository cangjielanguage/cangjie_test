// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 1\ntrue\n

interface I {}

interface J<X> {}

class Box<T> {}

class M1 <: J<Int64> {}

extend<T, U> Box<(T) -> U> <: I where U <: J<T> {
    func pack(u: U): Array<U> {
        return [u]
    }
}

func foo(x: Any): Bool {
    return x is M1
}

main() {
    let b = Box<(Int64) -> M1>()
    let packed = b.pack(M1())
    println(packed.size)
    println(foo(packed[0]))
}
