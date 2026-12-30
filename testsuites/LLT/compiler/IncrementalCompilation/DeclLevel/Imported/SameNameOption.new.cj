// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package dep

import p2.Foo

public struct S {
    public var x: Option<Foo> = Some(Foo())
    public var y: Int64 = 777
    public init() {}
}

public func makeS(): S { S() }
