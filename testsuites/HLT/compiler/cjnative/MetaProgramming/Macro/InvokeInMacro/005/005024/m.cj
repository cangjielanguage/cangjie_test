/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

macro package m

import std.ast.*

public macro M2(input: Tokens): Tokens {
    return input
}

public macro M1(input: Tokens): Tokens {
    return quote(@M2) + Token(TokenKind.NL, "\n") + input
}
