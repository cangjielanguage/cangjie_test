// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

interface Factory {
    func make<T>(x: T): Any
    func identity<T>(): Any
}

class Impl <: Factory {
    public func make<T>(x: T): Any {
        let f: () -> T = { => x }
        return f
    }

    public func identity<T>(): Any {
        let f: (T) -> T = { x: T => x }
        return f
    }
}

var factory: Factory = Impl()

func callMatch(a: Any): Int64 {
    match (a) {
        case f: () -> Int64 => f()
        case _ => -1
    }
}

func callAs(a: Any): Int64 {
    match (a as () -> Int64) {
        case Some(f) => f()
        case None => -1
    }
}

func callIfLet(a: Any): Int64 {
    if (let f: () -> Int64 <- a) {
        return f()
    }
    return -1
}

main(): Int64 {
    let generic = factory.make<Int64>(42)
    if (callMatch(generic) != 42 || callAs(generic) != 42 || callIfLet(generic) != 42) {
        return 1
    }

    let concrete: () -> Int64 = { => 7 }
    let erased: Any = concrete
    if (callMatch(erased) != 7 || callAs(erased) != 7 || callIfLet(erased) != 7) {
        return 2
    }

    let mismatch = factory.make<String>("captured")
    if (callMatch(mismatch) != -1 || callAs(mismatch) != -1 || callIfLet(mismatch) != -1) {
        return 3
    }
    let stringClosure = (mismatch as () -> String).getOrThrow()
    if (stringClosure() != "captured") {
        return 4
    }

    let intIdentity = (factory.identity<Int64>() as (Int64) -> Int64).getOrThrow()
    if (intIdentity(17) != 17) {
        return 5
    }
    let stringIdentity = (factory.identity<String>() as (String) -> String).getOrThrow()
    if (stringIdentity("argument") != "argument") {
        return 6
    }

    let restored = (generic as () -> Int64).getOrThrow()
    if (callMatch(restored) != 42 || callAs(restored) != 42) {
        return 7
    }
    if (callMatch(42) != -1 || callAs(42) != -1 || callIfLet(42) != -1) {
        return 8
    }
    return 0
}
