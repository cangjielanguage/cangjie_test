/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// COV-055: every binding form that can reuse the name of a function-level
// contract variable is legal: `let`, `var`, `for-in`, destructuring, nested
// functions, lambdas, `match` cases and `catch` parameters. The auxiliary
// rewrite is confined to the generated contract gate blocks, so each body keeps
// its own binding and the contract variable is untouched.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract [variable x: Int64 = 0]
func covShadowLet(): Int64 {
    let x = 1
    x
}

@Contract [variable x: Int64 = 0]
func covShadowVar(): Int64 {
    var x = 1
    x
}

@Contract [variable x: Int64 = 0]
func covShadowFor(xs: Array<Int64>): Int64 {
    var s = 0
    for (x in xs) {
        s += x
    }
    s
}

@Contract [variable x: Int64 = 0]
func covShadowDestructure(): Int64 {
    let (x, y) = (1, 2)
    x + y
}

@Contract [variable x: Int64 = 0]
func covShadowNestedFunc(): Int64 {
    func x(p: Int64): Int64 {
        p
    }
    x(1)
}

@Contract [variable x: Int64 = 0]
func covShadowLambda(): Int64 {
    let lam = { x: Int64 => x + 1 }
    lam(1)
}

@Contract [variable x: Int64 = 0]
func covShadowMatch(n: Int64): Int64 {
    match (n) {
        case x => x
    }
}

@Contract [variable x: Int64 = 0]
func covShadowCatch(): Int64 {
    try {
        throw Exception("e")
    } catch (x: Exception) {
        x.message.size
    }
}

main() {
    if (covShadowLet() != 1 || covShadowVar() != 1) {
        throw Exception("let/var binding was hijacked by the contract variable")
    }
    if (covShadowFor([1, 2, 3]) != 6 || covShadowDestructure() != 3) {
        throw Exception("for/destructuring binding was hijacked by the contract variable")
    }
    if (covShadowNestedFunc() != 1 || covShadowLambda() != 2) {
        throw Exception("nested function/lambda binding was hijacked by the contract variable")
    }
    if (covShadowMatch(7) != 7 || covShadowCatch() <= 0) {
        throw Exception("match/catch binding was hijacked by the contract variable")
    }
    println("ok")
}
