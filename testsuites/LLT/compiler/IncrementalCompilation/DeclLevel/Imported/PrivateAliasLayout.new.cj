// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package dep

private type T = (Int64, Int64, Int64, Int64)

public struct S {
    public var x: T = (111, 222, 333, 444)
    public var y: Int64 = 777
    public init() {}
}

public func makeS(): S { S() }
