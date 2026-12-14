// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package p2

public import p1.Orig as Aliased

public interface I1 {
    func extFn(): Int64
}

extend Aliased <: I1 {
    public func extFn(): Int64 {
        42
    }
}

public func make(): Aliased {
    Aliased()
}
