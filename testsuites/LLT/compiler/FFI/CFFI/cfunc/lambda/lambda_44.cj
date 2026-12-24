// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt_chir2hlir %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan r=6 p=7

class Box<T> {
    public static func s(x: Int64): Int64 { x + 1 }
    public static prop p: Int64 {
        get() { 7 }
    }
}

main(): Int64 {
    let f: CFunc<(Int64) -> Int64> = { v: Int64 =>
        func local<U>(y: Int64): Int64 { Box<U>.s(y) }
        local<Int64>(v)
    }
    let g: CFunc<() -> Int64> = { =>
        func local<U>(): Int64 { Box<U>.p }
        local<Int64>()
    }
    unsafe { println("r=${f(5)} p=${g()}") }
    0
}
