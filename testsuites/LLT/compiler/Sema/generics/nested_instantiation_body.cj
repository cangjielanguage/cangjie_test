// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: regex error: generic instantiation 'D<Int64>' causes ambiguous function 'g'

class E<T> {
    func g(_: T): Int64 { 0 }
    func g(_: Int64): Int64 { 1 }
}
class D<T> {
    func f(): Int64 {
        let e = E<T>()
        return e.g(1)
    }
}
extend<T> D<T> {}
main() {
    let d = D<Int64>()
    println(d.f())
}
