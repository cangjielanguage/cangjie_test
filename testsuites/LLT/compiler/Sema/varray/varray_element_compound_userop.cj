// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan 11
// ASSERT: scan 1

var visits = 0

func index(): Int64 {
    visits += 1
    0
}

struct S {
    public var v: Int64
    public init(x: Int64) { v = x }
    public operator func +(other: S): S { return S(v + other.v) }
}
main(): Int64 {
    var va = VArray<S, $2>(repeat: S(1))
    va[index()] += S(10)
    if (va[0].v != 11 || visits != 1) { return 1 }
    println(va[0].v)
    println(visits)
    return 0
}
