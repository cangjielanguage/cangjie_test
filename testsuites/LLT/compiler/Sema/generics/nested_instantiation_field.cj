// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: regex error: generic instantiation 'A<Int64>' causes ambiguous function 'm'

class G<T> {
    func m(_: Int64): Unit {}
}
extend<U> G<U> {
    func m(_: U): Unit {}
}
class A<T> {
    var v = G<T>()
}
extend<W> A<W> {}

main(): Int64 {
    A<Int64>()
    0
}
