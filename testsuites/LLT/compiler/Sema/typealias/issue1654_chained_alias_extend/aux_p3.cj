// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package p3

import p1.Orig

public type T1 = Orig

public type T2 = T1

public interface I1 {
    func extFn(): Int64
}

extend T2 <: I1 {
    public func extFn(): Int64 {
        55
    }
}
