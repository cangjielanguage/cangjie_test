// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output
// ASSERT: scan-1 causes ambiguous function 'f'
// ASSERT: scan-2 found candidate
// ASSERT: scan-1 1 error generated

interface Foo {}
interface Bar {}
class Both <: Foo & Bar {}
interface Left<X> {
    func f(x: X): Int64 { 1 }
}
interface Right {
    func f(x: Int64): Int64 { 2 }
}
class Box<T, U> {}
extend<X, Y> Box<X, Y> <: Right where X <: Bar {}
extend<T, U> Box<T, U> <: Left<U> where T <: Foo {}

main() {
    let ok = Box<Both, String>()
    let conflict = Box<Both, Int64>()
}
