// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package lib
public open class Base {
    public init() {}
}
public class D <: Base {
    public init() {}
}
extend Base <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit { println("Base closed") }
}
