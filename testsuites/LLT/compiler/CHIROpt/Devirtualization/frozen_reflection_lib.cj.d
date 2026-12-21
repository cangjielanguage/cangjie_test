// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package reflpkg

public interface I<T> {
    func get(): T
    func echo<U>(value: U): U
}
public class C<T> <: I<T> {
    let value: T
    public init(value: T) { this.value = value }
    @Frozen
    public func get(): T { value }
    public func echo<U>(value: U): U { value }
}
public struct S<T> <: I<T> {
    let value: T
    public init(value: T) { this.value = value }
    public func get(): T { value }
    public func echo<U>(value: U): U { value }
}
public interface Default<T> {
    func defaultValue(value: T): T { value }
}
public class D<T> <: Default<T> {}
public func make(value: Int64): I<Int64> { C<Int64>(value) }
public func callGet(value: I<Int64>): Int64 { value.get() }
public func run(): Int64 {
    let value: I<Int64> = C<Int64>(5)
    value.get()
}
public func exercise(): Int64 {
    let cls: I<Int64> = C<Int64>(5)
    let st: I<Int64> = S<Int64>(7)
    let def: Default<Int64> = D<Int64>()
    cls.get() + cls.echo<Int64>(6) + st.get() + st.echo<Int64>(8) + def.defaultValue(9)
}
