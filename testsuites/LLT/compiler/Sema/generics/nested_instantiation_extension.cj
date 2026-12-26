// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: regex error: generic instantiation 'H<Int64>' causes ambiguous function 'f'

class G<T> {
    func f(a: T): Int64 { return 1 }
    func f(a: Int64): Int64 { return 2 }
}
class H<T> { }
extend<U> H<U> {
    func m(a: G<U>): G<U> { return a }
}
main(): Int64 {
    let h = H<Int64>()
    return 0
}
