// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Macro definition library for test_macro_pkg_attrib_1734.cj: dotted package
// `a.b` whose macro symbol (macroCall_c_M_a_b) collides with package `a_b`.

macro package a.b

import std.ast.Tokens

public macro M(input: Tokens): Tokens {
    let _ = input.toString()
    return quote(print("PKG-AB\n"))
}
