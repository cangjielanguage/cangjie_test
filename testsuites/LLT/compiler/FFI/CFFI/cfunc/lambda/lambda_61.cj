// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan r=6

class Box<T> {
    func make(): CFunc<(Int64) -> Int64> {
        { x: Int64 => func helper(y: Int64): Int64 { y + 1 }; helper(x) }
    }
}

main(): Int64 {
    let f = Box<Int64>().make()
    unsafe { println("r=${f(5)}") }
    0
}
