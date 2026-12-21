// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt_chir2hlir %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan r=7 i=9

class Box<T> {
    public static let c: Int64 = 7
}

open class P {
    public static var c: Int64 = 3
}

class D<T> <: P {
    func make(): CFunc<() -> Int64> {
        { => D<T>.c = 9; D<T>.c }
    }
}

class E<T> {
    func make(): CFunc<() -> Int64> {
        { => Box<T>.c }
    }
}

main(): Int64 {
    let f = E<Int64>().make()
    let g = D<Int64>().make()
    unsafe { println("r=${f()} i=${g()}") }
    0
}
