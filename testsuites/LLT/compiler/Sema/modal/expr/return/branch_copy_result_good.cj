// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Copy-typed results of an 'if' / 'match' / 'try' expression used as an implicit return must be treated as external
// values, so returning them as an interface / ToString from @local! / @local? functions is allowed.

// EXEC: %compiler %local %f -Woff all -o %output

interface I {
    func get(this @local?): Int64
}

struct S <: Copyable & I {
    let v: Int64
    init(x: Int64) { v = x }
    public func get(this @local?): Int64 { v }
}

func ifFull(x: Int64, k: Int64): I @local! {
    if (k == 0) { S(x) } else { S(x + 1) }
}

func ifHalf(x: Int64, k: Int64): I @local? {
    if (k == 0) { S(x) } else { S(x + 1) }
}

func ifElseIf(x: Int64, k: Int64): I @local! {
    if (k == 0) {
        S(x)
    } else if (k == 2) {
        S(x + 2)
    } else {
        S(x + 1)
    }
}

func ifNested(x: Int64, k: Int64): I @local! {
    if (k == 0) { S(x) } else { if (k == 2) { S(x + 2) } else { S(x + 1) } }
}

func ifBlock(x: Int64, k: Int64): I @local! {
    if (k == 0) {
        let y = x
        S(y)
    } else {
        let z = x + 1
        S(z)
    }
}

func ifParam(x: Int64, k: Int64): ToString @local! {
    if (k == 0) { x } else { x + 1 }
}

func ifTuple(x: Int64, k: Int64): ToString @local! {
    let t = (x, x)
    if (k == 0) { t[0] } else { t[1] + 1 }
}

func ifLiteral(k: Int64): ToString @local? {
    if (k == 0) { 1 } else { 2 }
}

func matchFull(x: Int64, k: Int64): I @local! {
    match (k) {
        case 0 => S(x)
        case _ => S(x + 1)
    }
}

func matchHalf(x: Int64, k: Int64): I @local? {
    match (k) {
        case 0 => S(x)
        case _ => S(x + 1)
    }
}

func matchBlock(x: Int64, k: Int64): I @local! {
    match (k) {
        case 0 =>
            let y = x
            S(y)
        case _ =>
            let z = x + 1
            S(z)
    }
}

func matchParam(x: Int64, k: Int64): ToString @local! {
    match (k) {
        case 0 => x
        case _ => x + 1
    }
}

func matchTuple(x: Int64, k: Int64): ToString @local! {
    let t = (x, x)
    match (k) {
        case 0 => t[0]
        case _ => t[1] + 1
    }
}

func tryFull(c: Bool): I @local! {
    try { if (c) { throw Exception("e") }; S(5) } catch (_: Exception) { S(6) }
}

func tryHalf(c: Bool): I @local? {
    try { if (c) { throw Exception("e") }; S(5) } catch (_: Exception) { S(6) }
}

func tryFinally(c: Bool): I @local! {
    try { S(5) } catch (_: Exception) { S(6) } finally { 1 }
}

func tryBlock(c: Bool): I @local! {
    try { if (c) { throw Exception("e") }; S(5) } catch (_: Exception) {
        let y = 6
        S(y)
    }
}

func tryMultiCatch(c: Bool): I @local! {
    try { if (c) { throw Exception("e") }; S(5) } catch (_: Exception) { S(6) } catch (_: Error) { S(7) }
}

func tryNested(c: Bool): I @local! {
    try { try { if (c) { throw Exception("e") }; S(5) } catch (_: Exception) { S(6) } } catch (_: Exception) { S(7) }
}

func tryParam(c: Bool): ToString @local! {
    try { if (c) { throw Exception("e") }; 5 } catch (_: Exception) { 6 }
}

func tryThrowingBranch(): I @local! {
    try { throw Exception("e") } catch (_: Exception) { S(6) }
}

func tryReturningBranch(c: Bool): I @local! {
    try { if (c) { throw Exception("e") }; S(5) } catch (_: Exception) { return S(6) }
}

main() {}
