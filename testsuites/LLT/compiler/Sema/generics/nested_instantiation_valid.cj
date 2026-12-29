// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

class G<T> {
    func f(_: T): Int64 { 1 }
    func f(_: Int64): Int64 { 2 }
}

class H<T> {
    let value = G<T>()
}

extend<U> H<U> {
    func nested(_: H<Array<U>>): Unit {}
    func self(): H<U> { this }
    func read(g: G<U>): Int64 { g.f(0) }
}

main(): Int64 {
    let h = H<String>()
    if (h.self().read(h.value) == 2 && h.value.f("x") == 1) { 0 } else { 1 }
}
