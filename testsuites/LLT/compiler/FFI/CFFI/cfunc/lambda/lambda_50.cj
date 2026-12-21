// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt_chir2hlir %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan inherited=6
// ASSERT: scan concrete=6
// ASSERT: scan generic_parent=6

open class P {
    public static func s(x: Int64): Int64 { x + 1 }
}

open class Q<T> {
    public static func s(x: Int64): Int64 { x + 1 }
}

class D<T> <: P {
    func make(): CFunc<(Int64) -> Int64> {
        { x: Int64 => s(x) }
    }
}

class E<T> <: P {
    func make(): CFunc<(Int64) -> Int64> {
        { x: Int64 => E<Int64>.s(x) }
    }
}

class F<T> <: Q<Int64> {
    func make(): CFunc<(Int64) -> Int64> {
        { x: Int64 => s(x) }
    }
}

main(): Int64 {
    let a = D<Int64>().make()
    unsafe { println("inherited=${a(5)}") }
    let b = E<String>().make()
    unsafe { println("concrete=${b(5)}") }
    let c = F<String>().make()
    unsafe { println("generic_parent=${c(5)}") }
    0
}
