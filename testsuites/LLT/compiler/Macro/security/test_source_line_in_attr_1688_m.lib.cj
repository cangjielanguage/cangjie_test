// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

macro package m_line

import std.ast.*

public macro AttrLine(attr: Tokens, input: Tokens): Tokens {
    let s = attr.toString()
    return quote(println($(s)))
}
