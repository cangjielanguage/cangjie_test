// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

macro package define

internal import std.ast.Tokens

public macro GenWherePctor(input: Tokens): Tokens {
    let _ = input.toString()
    return quote(A() where T <: Int64 {})
}
