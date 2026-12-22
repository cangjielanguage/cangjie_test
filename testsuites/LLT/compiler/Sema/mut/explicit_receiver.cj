// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %f %cmp_opt

interface I {
    func g(): Int64 { 1 }
    prop value: Int64 { get() { 2 } }
}

struct S <: I {
    static func helper(): Int64 { 3 }
    mut func run(other: S): Int64 {
        func local(): Int64 { 4 }
        let f = { => other.g() + other.value + helper() + local() }
        g() + value + f()
    }
}

main() {
    var s = S()
    println(s.run(S()))
}
