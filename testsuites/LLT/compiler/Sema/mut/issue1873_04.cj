// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface I1 {
    mut func f(_: Int64): Unit
}

interface I2 {
    mut func f(_: Int64): Unit
    func f(_: String): Int64
}

struct S <: I1 & I2 {
    var n = 0
    public mut func f(x: Int64): Unit { n = x }
    public func f(_: String): Int64 { n }
}

main(): Int64 {
    var s = S()
    s.f(42)
    if (s.f("result") == 42) { 0 } else { 1 }
}
