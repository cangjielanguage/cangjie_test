// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression guard for issue #1643: a backquoted package identifier with
// '.', '-' or ' ' separators must keep all scanned prefix segments instead of
// being overwritten by the last segment.
// EXEC: %compiler %f -o %output
// EXEC-PIPE-0: %run %run_opt %output %run_args 2>&1 | compare %f

import std.ast.*

main() {
    println(quote(import `simple`.hello).toString())
    println(quote(import `completely_ignored-bar`.hello).toString())
    println(quote(import `foo.bar-baz qux`.member).toString())
    println(quote(import `a-b-c`.x).toString())
    return 0
}

// ASSERT: scan import `simple`.hello
// ASSERT: scan import `completely_ignored-bar`.hello
// ASSERT: scan import `foo.bar-baz qux`.member
// ASSERT: scan import `a-b-c`.x
