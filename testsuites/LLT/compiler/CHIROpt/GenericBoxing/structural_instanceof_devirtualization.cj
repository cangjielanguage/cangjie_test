// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %disableFuncInlining %enableDevirtualization %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -Os %disableFuncInlining %enableDevirtualization %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -Oz %disableFuncInlining %enableDevirtualization %f -o %output
// RUN-EXEC: %run %output

open class Base {}
class Sub <: Base {
    public let tag: Int64 = 77
}
interface Probe {
    func tuple<T>(value: T): Bool
    func function<T>(value: T): Bool
    func castFunction<T>(value: T): Int64
    func crossedTuple<T>(value: T): Bool
    func crossedFunction<T>(value: T): Bool
    func crossedCastFunction<T>(value: T): Int64
    func contravariantFunction<T>(value: T): Bool
}
class ConcreteProbe <: Probe {
    public func tuple<T>(value: T): Bool {
        value is (Sub, Int64)
    }
    public func function<T>(value: T): Bool {
        value is () -> Sub
    }
    public func castFunction<T>(value: T): Int64 {
        if (let Some(fn) <- (value as () -> Sub)) {
            return fn().tag
        }
        return -1
    }
    public func crossedTuple<T>(value: T): Bool {
        value is (Sub, Base)
    }
    public func crossedFunction<T>(value: T): Bool {
        value is (Sub) -> Sub
    }
    public func crossedCastFunction<T>(value: T): Int64 {
        if (let Some(fn) <- (value as (Sub) -> Sub)) {
            return fn(Sub()).tag
        }
        return -1
    }
    public func contravariantFunction<T>(value: T): Bool {
        value is (Base) -> Base
    }
}
func specific(): () -> Sub { { => Sub() } }
func general(): () -> Base { { => Base() } }
func specificWithArgument(): (Base) -> Sub { { _: Base => Sub() } }
func generalWithArgument(): (Base) -> Base { { _: Base => Base() } }
func narrowWithArgument(): (Sub) -> Sub { { _: Sub => Sub() } }

main(): Int64 {
    let checker: Probe = ConcreteProbe()
    let tuple: (Base, Int64) = (Sub(), 42)
    let wrongTuple: (Base, Int64) = (Base(), 42)
    if (!checker.tuple(tuple) || checker.tuple(wrongTuple)) {
        return 1
    }
    let fn: () -> Base = specific()
    let wrongFn: () -> Base = general()
    if (!checker.function(fn) || checker.castFunction(fn) != 77 ||
        checker.function(wrongFn) || checker.castFunction(wrongFn) != -1) {
        return 2
    }
    // Neither static tuple type is a subtype of the other, but their values can still match.
    let crossed: (Base, Sub) = (Sub(), Sub())
    let wrongCrossed: (Base, Sub) = (Base(), Sub())
    if (!checker.crossedTuple(crossed) || checker.crossedTuple(wrongCrossed)) {
        return 3
    }
    // Return covariance and parameter contravariance also allow incomparable static function types.
    let crossedFn: (Base) -> Base = specificWithArgument()
    let wrongCrossedFn: (Base) -> Base = generalWithArgument()
    if (!checker.crossedFunction(crossedFn) || checker.crossedCastFunction(crossedFn) != 77 ||
        checker.crossedFunction(wrongCrossedFn) || checker.crossedCastFunction(wrongCrossedFn) != -1) {
        return 4
    }
    let broadArgument: (Sub) -> Sub = specificWithArgument()
    let narrowArgument: (Sub) -> Sub = narrowWithArgument()
    if (!checker.contravariantFunction(broadArgument) || checker.contravariantFunction(narrowArgument)) {
        return 5
    }
    return 0
}
