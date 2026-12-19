/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Bootstrap stub of macro package b: same package name as macro_import_60001.cj,
// but without importing package a, so that package a can be compiled first.
macro package b

import std.ast.*

public macro MB(input: Tokens): Tokens {
    return quote(43)
}
