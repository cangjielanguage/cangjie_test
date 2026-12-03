/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan mismatched types

// gc-issue-1377-coalescing-external-smuggle: coalescing into an @local! parameter obeys the desugared binding rule
// Intent: p ?? d with p: ?C @local! and d: C @local! desugars to a match whose Some binding degrades the payload to @local?, so sink(p ?? d) with sink(x: C @local!) must be rejected exactly like its desugared match spelling. The sugar silently accepting the external payload turns this case red.
// Steps:
//   1. Declare: class C; sink(x: C @local!): Int64; f(p: ?C @local!, d: C @local!): Int64 returning sink(p ?? d).
//   2. Trigger: the coalescing call inside f; main body empty.
//   3. Assert: compile-time rejection anchored on the mismatched-types diagnostic; the desugared match spelling of the same call is rejected with the same diagnostic, so the sugar must not be quieter.

class C {
    var v: Int64 = 0
}

func sink(x: C @local!): Int64 {
    return x.v
}

func f(p: ?C @local!, d: C @local!): Int64 {
    return sink(p ?? d)
}

main(): Int64 {
    return 0
}
