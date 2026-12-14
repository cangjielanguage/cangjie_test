// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./copy_return_exclave_ast.py
// EXEC: %compiler %local %cmp_opt %f --dump-ast -Woff all -o %output
// EXEC: %python copy_return_exclave_ast.py copy_return_exclave_good_AST/4_sema_ast.txt
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %local %cmp_opt %enableO2 %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface I { func get(this @local?): Int64 }

struct C <: Copyable & I {
    let value: Int64
    init(value: Int64) { this.value = value }
    public func get(this @local?): Int64 { value }
}

struct S <: I {
    let value: Int64
    exclave init(this @local!, value: Int64) { this.value = value }
    public func get(this @local?): Int64 { value }
}

struct G<T> <: I {
    let payload: T
    let value: Int64
    exclave init(this @local!, payload: T @local!, value: Int64) {
        this.payload = payload
        this.value = value
    }
    public func get(this @local?): Int64 { value }
}

func touch(x: I @local!): Unit { if (x.get() != 0) { throw Exception("touch") } }

func explicit(x: Int64): I @local! {
    touch(C(0))
    return C(x)
}

func optional(x: Int64): ?I @local! {
    touch(C(0))
    C(x)
}

func explicitOptional(x: Int64): ??I @local? {
    touch(C(0))
    return C(x)
}

func branch(first: Bool): ?I @local! {
    touch(C(0))
    if (first) { return C(3) } else { C(4) }
}

func explicitBranch(first: Bool): ?I @local! {
    touch(C(0))
    return if (first) { return C(17) } else { C(18) }
}

func fromLoop(): ?I @local! {
    touch(C(0))
    for (i in 0..3) {
        if (i == 1) { return C(i) }
    }
    exclave { None }
}

func generic<T>(x: T @local!): ?I @local! where T <: Copyable & I {
    touch(C(0))
    return x
}

exclave func nested(x: Int64): ?I @local! {
    let f: () -> ?I @local! = { => C(x) }
    f()
}

var trace: Int64 = 0

func externalStruct(value: S @local!): S @local! {
    touch(C(0))
    return value
}

func externalCleanup(value: S @local!): S @local! {
    touch(C(0))
    try {
        return value
    } finally {
        trace++
    }
}

func externalGeneric<T>(value: G<T> @local!): G<T> @local! {
    touch(C(0))
    return value
}

func same(x: C @local!): C @local! { x }
func heap(x: C): I { return x }
func copyMode(x: C): C @local? { x }
class N {}
func noncopy(x: N @local!): N @local? { x }
func abrupt(): ?I @local! { throw Exception("abrupt") }
exclave func already(x: Int64): ?I @local! { C(x) }
func existing(x: Int64): ?I @local! { exclave { return C(x) } }

func read(x: ?I @local?): Int64 {
    match (x) {
        case Some(value) => value.get()
        case None => -1
    }
}

func readNested(x: ??I @local?): Int64 {
    match (x) {
        case Some(value) => read(value)
        case None => -1
    }
}

main(): Int64 {
    if (explicit(2).get() != 2 || read(optional(5)) != 5 || readNested(explicitOptional(6)) != 6) { return 1 }
    if (read(branch(true)) != 3 || read(branch(false)) != 4 || read(fromLoop()) != 1) { return 2 }
    if (read(explicitBranch(true)) != 17 || read(explicitBranch(false)) != 18) { return 8 }
    if (read(generic(C(8))) != 8 || read(nested(9)) != 9) { return 3 }
    let copy: C @local! = C(10)
    if (same(copy).get() != 10 || heap(C(11)).get() != 11 || copyMode(C(14)).get() != 14) { return 5 }
    if (read(already(12)) != 12 || read(existing(13)) != 13) { return 6 }
    let external: S @local! = S(21) @local!
    let genericValue: G<Int64> @local! = G<Int64>(1, 22) @local!
    trace = 0
    if (externalStruct(external).get() != 21 || externalCleanup(external).get() != 21 || trace != 1 ||
        externalGeneric(genericValue).get() != 22) { return 10 }
    0
}
