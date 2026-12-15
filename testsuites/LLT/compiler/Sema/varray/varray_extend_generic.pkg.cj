// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package varray_generic_extension

extend<T> VArray<CPointer<T>, $2> where T <: CType {
    public func get(): Int64 { 7 }
    public func echo(value: T): T { value }
}

extend<T> VArray<CPointer<T>, $3> where T <: CType {
    public func get(): Int64 { 9 }
}

extend VArray<CPointer<Int64>, $2> {
    public func signedTag(): Int64 { 11 }
}

extend VArray<CPointer<UInt64>, $2> {
    public func unsignedTag(): Int64 { 13 }
}

extend<T> VArray<CPointer<CPointer<T>>, $2> where T <: CType {
    public func nested(value: T): T { value }
}

extend<T> VArray<VArray<CPointer<T>, $2>, $3> where T <: CType {
    public func nestedArray(value: T): T { value }
}

struct Box<T> {
    public var value: Int64 = 7
}

extend<T> VArray<Box<T>, $2> {
    public func boxed(value: T): T { value }
}
