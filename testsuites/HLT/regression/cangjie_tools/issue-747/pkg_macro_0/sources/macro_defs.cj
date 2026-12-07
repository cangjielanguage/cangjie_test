/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

macro package corp::pkg_macro_0

import std.ast.*

public macro mfunc_868616(attr: Tokens, input: Tokens): Tokens {
    let _sz: Int64 = attr.size
    return quote($(input))
}

public macro mfunc_868617(input: Tokens): Tokens {
    return quote($(input))
}

public macro mfunc_868618(attr: Tokens, input: Tokens): Tokens {
    return quote($(input))
}

public macro mfunc_868619(input: Tokens): Tokens {
    return input
}
