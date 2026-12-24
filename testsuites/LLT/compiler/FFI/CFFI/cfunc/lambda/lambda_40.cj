// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt_chir2hlir %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan r=6

class Box<T> {
    static func s(x: Int64): Int64 { x + 1 }
    func make(): CFunc<(Int64) -> Int64> {
        { x: Int64 => Box<Int64>.s(x) }
    }
}

main(): Int64 {
    let f = Box<Int64>().make()
    unsafe { println("r=${f(5)}") }
    0
}
