// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

open class Sub <: Base {
    public var b: Int64 = 2
    public var refField: Box<Int64> = Box<Int64>(99)
    public func getB(): Int64 { b }
    public func getRef(): Int64 { refField.value }
}
class Box<T> { public var value: T; public init(v: T) { value = v } }

class Leaf <: Sub {
    public var leaf: Int64 = 3
    public func getLeaf(): Int64 { leaf }
}
