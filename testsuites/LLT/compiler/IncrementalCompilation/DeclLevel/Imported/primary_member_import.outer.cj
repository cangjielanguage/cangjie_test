// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package layout

public struct Outer {
    public Outer(public var s: Inner, public var tail: Int64) {}
}
public func mkOuter(): Outer { Outer(Inner(), 99) }
public class Holder {
    public var o: Outer = mkOuter()
    public var after: Int64 = 777
}
