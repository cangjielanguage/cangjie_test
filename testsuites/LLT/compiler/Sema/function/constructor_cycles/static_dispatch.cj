// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan 7,7,7,7,7,7,7,7

interface InterfaceI {
    static func hook(): Int64 { InterfaceC().v }
    static func go(): Int64 { hook() }
}
class InterfaceC <: InterfaceI {
    let v: Int64
    public static func hook(): Int64 { 7 }
    init() { v = InterfaceC.go() }
}

open class ParentB {
    public static func hook(): Int64 { ParentC().v }
    public static func go(): Int64 { hook() }
}
class ParentC <: ParentB {
    let v: Int64
    public redef static func hook(): Int64 { 7 }
    init() { v = ParentC.go() }
}

interface GenericI {
    static func hook(): Int64 { GenericC().v }
}
class GenericD <: GenericI {
    public static func hook(): Int64 { 7 }
}
func Genericrun<T>(): Int64 where T <: GenericI { T.hook() }
class GenericC {
    let v: Int64
    init() { v = Genericrun<GenericD>() }
}

interface PropertyI {
    static prop hook: Int64 { get() { PropertyC().v } }
}
class PropertyD <: PropertyI {
    public static prop hook: Int64 { get() { 7 } }
}
func Propertyrun<T>(): Int64 where T <: PropertyI { T.hook }
class PropertyC {
    let v: Int64
    init() { v = Propertyrun<PropertyD>() }
}

open class FieldB {
    public static func hook(): Int64 { FieldC().x }
    let x = hook()
    init() {}
}
class FieldC <: FieldB {
    public redef static func hook(): Int64 { 7 }
    init() { super() }
}

open class StaticPropB {
    public static prop hook: Int64 { get() { StaticPropC().x } }
    let x = hook
    init() {}
}
class StaticPropC <: StaticPropB {
    public redef static prop hook: Int64 { get() { 7 } }
    init() { super() }
}

abstract class AbstractB {
    public static func hook(): Int64 { AbstractC().x }
    let x = hook()
}
class AbstractC <: AbstractB {
    public redef static func hook(): Int64 { 7 }
}

interface DefaultI { static func hook(): Int64 { DefaultC().x } }
open class DefaultB <: DefaultI {
    let x = hook()
    init() {}
}
class DefaultC <: DefaultB {
    public redef static func hook(): Int64 { 7 }
    init() { super() }
}

main() {
    let methods = "${InterfaceC().v},${ParentC().v},${GenericC().v},${PropertyC().v}"
    println("${methods},${FieldC().x},${StaticPropC().x},${AbstractC().x},${DefaultC().x}")
}
