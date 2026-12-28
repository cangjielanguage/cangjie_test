// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package api

import std.core

public type Signature = ((Int64) -> Int64)
public type Handler = CFunc<(Signature)>

public func pass(f: CFunc<((Int64) -> Int64)>): core.CFunc<Signature> { f }

public func apply(f: CFunc<Signature>): Int64 {
    unsafe { f(41) }
}
