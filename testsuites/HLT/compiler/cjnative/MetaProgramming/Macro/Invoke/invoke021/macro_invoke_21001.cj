/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// DEPENDENCE: define_pair.cj %n.expect.out
// EXEC: %compiler %cmp_macro define_pair.cj
// EXEC: %run_macro %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Legal-path coverage for issue #1756: attribute macro calls with attr tokens,
// arguments and a child macro call exercise the full MacroCall
// serialization/deserialization round trip between the compiler client and
// the macro evaluation server. Legal messages must keep expanding identically
// after the null/default-field guards are added.
// Malformed-message negative cases (absent ItemInfo key/value/sValue/tValue and
// absent TokensValue.val in both call and result directions) cannot be
// constructed in LLT because they require injecting hand-crafted flatbuffers
// into the macro server pipe; those paths are covered by the compiler-side
// unit tests in compiler!2573 (unittests/Macro/LSPDeserGuardTest.cpp).

package test

import m.*
import std.ast.*

main(): Int64 {
    @Pair[v](3)
    println("v: ${v}")
    let r = @Inner(10)
    println("r: ${r}")
    return 0
}
