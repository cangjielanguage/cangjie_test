/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// DEPENDENCE: define_a.cj define_b_stub.cj
// EXEC: %compiler %cmp_macro define_b_stub.cj
// EXEC: %compiler %cmp_macro define_a.cj
// ERRCHECK: %compiler %cmp_macro %f

// Real macro package b: re-exports the macros of package a while package a
// re-exports the macros of package b. Compiling this package against the cjo
// of package a (which itself depends on b) makes the two macro packages
// mutually refer to each other in the dependency graph.
macro package b

import std.ast.*

// Package b publicly re-exports the macros of package a.
public import a.*

public macro MB(input: Tokens): Tokens {
    return quote(43)
}
// ASSERT: scan module_same_name_with_indirect_dependent_pkg
