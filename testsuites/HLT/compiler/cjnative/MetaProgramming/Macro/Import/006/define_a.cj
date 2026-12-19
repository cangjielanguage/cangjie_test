/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

macro package a

import std.ast.*

// Package a publicly re-exports the macros of package b.
public import b.*

public macro MA(input: Tokens): Tokens {
    return quote(42)
}
