// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface Writable { mut prop value: Int64 }
var storedValue: Int64 = 0
interface DefaultWritable {
    mut prop value: Int64 {
        get() { storedValue }
        set(value) { storedValue = value }
    }
}
class WithSetter <: Writable & DefaultWritable {}

open class Base {}
class Derived <: Base {}

interface RequiresBase {
    func make(): Base
    static func create(): Base
}
interface ReturnsDerived {
    func make(): Derived { Derived() }
    static func create(): Derived { Derived() }
}
class CompatibleDefaults <: RequiresBase & ReturnsDerived {}
class CompatibleDefaultsReversed <: ReturnsDerived & RequiresBase {}

interface RequiresDerived {
    func make(): Derived
    static func create(): Derived
}
interface ReturnsBase {
    func make(): Base { Base() }
    static func create(): Base { Base() }
}
class ExplicitOverrides <: RequiresDerived & ReturnsBase {
    public func make(): Derived { Derived() }
    public static func create(): Derived { Derived() }
}

abstract class AbstractRequirements {
    public func make(): Base
    public mut prop value: Int64
}
abstract class DeferredRequirements <: AbstractRequirements {}
class ConcreteRequirements <: DeferredRequirements {
    private var stored: Int64 = 0

    public override func make(): Derived { Derived() }
    public mut override prop value: Int64 {
        get() { stored }
        set(v) { stored = v }
    }
}

func makeStatic<T>(): Base where T <: RequiresBase {
    T.create()
}

main(): Int64 {
    let writable: Writable = WithSetter()
    writable.value = 3
    let first: RequiresBase = CompatibleDefaults()
    let second: RequiresBase = CompatibleDefaultsReversed()
    let fixed: RequiresDerived = ExplicitOverrides()
    let fromAbstract: AbstractRequirements = ConcreteRequirements()
    fromAbstract.value = 9
    if (writable.value == 3 && first.make() is Derived && second.make() is Derived &&
        makeStatic<CompatibleDefaults>() is Derived && makeStatic<CompatibleDefaultsReversed>() is Derived &&
        fixed.make() is Derived && ExplicitOverrides.create() is Derived &&
        fromAbstract.value == 9 && fromAbstract.make() is Derived) {
        0
    } else {
        1
    }
}
