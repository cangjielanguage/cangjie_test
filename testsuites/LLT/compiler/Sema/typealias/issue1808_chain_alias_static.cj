// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 42

class G<T, U> {
    let v: U
    init(v: U) { this.v = v }
    static func mk(u: U, t: T): G<T, U> {
        let g = G<T, U>(u)
        return g
    }
}

type A<T, U> = G<T, U>
type B<X> = A<Int64, X>

main(): Int64 {
    let g = B.mk(42, 7)
    println("${g.v}")
    0
}
