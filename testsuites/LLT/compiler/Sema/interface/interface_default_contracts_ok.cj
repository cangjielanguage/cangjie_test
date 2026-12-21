// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

open class Bound {}
class Derived <: Bound {}
class Other {}

interface RequiresDerived { func accept<T>(x: T): Int64 where T <: Derived }
interface AcceptsBound { func accept<U>(x: U): Int64 where U <: Bound { 1 } }
class WiderDefault <: RequiresDerived & AcceptsBound {}

interface RequiresOther { func accept<T>(x: T): Int64 where T <: Other }
abstract class DeferredRequirements <: RequiresOther & AcceptsBound {}
class ExplicitImplementation <: DeferredRequirements {
    public func accept<T>(x: T): Int64 { 2 }
}

interface ARequiresBound { func accept<T>(x: T): Int64 where T <: Bound }
interface ZUnconstrainedDefault { func accept<U>(x: U): Int64 { 4 } }
class SharedDefault <: ARequiresBound & RequiresOther & ZUnconstrainedDefault {}

interface Marker {}
class Both <: Bound & Marker {}
interface RequiresBoth { func accept<T>(x: T): Int64 where T <: Bound & Marker }
class MultipleBounds <: RequiresBoth & AcceptsBound {}

interface RequiresConst { const func value(): Int64 }
interface ConstDefault { const func value(): Int64 { 3 } }
class ConstImplementation <: RequiresConst & ConstDefault {
    public const init() {}
}

interface PlainDefault { func value(): Int64 { 1 } }
abstract class DeferredConst <: RequiresConst & PlainDefault {
    public const init() {}
}
class ExplicitConst <: DeferredConst {
    public const init() {}
    public const func value(): Int64 { 5 }
}

const func read<T>(v: T): Int64 where T <: RequiresConst {
    v.value()
}

const result = read(ConstImplementation())
const explicitResult = read(ExplicitConst())

main(): Int64 {
    let first: RequiresDerived = WiderDefault()
    let second: RequiresOther = ExplicitImplementation()
    let third: AcceptsBound = ExplicitImplementation()
    let sharedBound: ARequiresBound = SharedDefault()
    let sharedOther: RequiresOther = SharedDefault()
    let multiple: RequiresBoth = MultipleBounds()
    if (first.accept(Derived()) == 1 && second.accept(Other()) == 2 && third.accept(Bound()) == 2 &&
        sharedBound.accept(Bound()) == 4 && sharedOther.accept(Other()) == 4 && multiple.accept(Both()) == 1 &&
        result == 3 && explicitResult == 5) {
        0
    } else {
        1
    }
}
