// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.py
// EXEC: %python %n.py %f %cjc

package demo

let t: (Int64, Int64) = (1, 2)
let u = t
let v = u
let nested = (v, (3, 4))
let (left, right) = (u, v)

func localAlias(): Int64 {
    var x = t
    return x[0]
}

func reassignedAlias(): Int64 {
    var x = (0, 0)
    x = t
    return x[0]
}

func globalAlias(): Int64 { return u[0] }

func globalAliasChain(): Int64 { return v[0] }

func nestedAlias(): Int64 {
    var x = nested
    var y = x[0]
    return y[0]
}

func patternAlias(): Int64 { return left[0] + right[0] }

main(): Int64 {
    println(localAlias())
    println(reassignedAlias())
    println(globalAlias())
    println(globalAliasChain())
    println(nestedAlias())
    println(patternAlias())
    return 0
}
