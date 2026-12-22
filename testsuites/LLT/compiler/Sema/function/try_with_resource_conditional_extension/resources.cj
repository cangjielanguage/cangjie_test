// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package resources

internal interface IRes <: Resource {}

public open class Base <: IRes {
    public func isClosed(): Bool { false }
    public func close(): Unit { println("base closed") }
}

public class D <: Base {}

public class ResBox<T> {}

// The client can use ResBox<D> as a Resource, but cannot import the bound IRes.
extend<T> ResBox<T> <: IRes where T <: IRes {
    public func isClosed(): Bool { false }
    public func close(): Unit { println("box closed") }
}

public class WithClose<T> {
    public func close(): Unit {}
}

extend<T> WithClose<T> <: IRes where T <: IRes {
    public func isClosed(): Bool { false }
}

// The implemented interface is still internal, but the bound is visible.
public class VisibleBox<T> {}

extend<T> VisibleBox<T> <: IRes where T <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit { println("visible closed") }
}
