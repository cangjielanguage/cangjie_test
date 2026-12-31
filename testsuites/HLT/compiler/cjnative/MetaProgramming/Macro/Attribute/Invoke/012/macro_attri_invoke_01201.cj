/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// DEPENDENCE: define_01201.cj
// EXEC: %compiler %cmp_macro define_01201.cj
// ERRCHECK: %run_macro %compiler %cmp_opt %f -o %output

// Regression guard for issue #1655: replacing the only enum constructor by an
// attribute macro that returns empty Tokens() must be rejected with
// macro_expect_enum_constructor instead of silently producing a 0-constructor enum.

package test

import define_01201.*

enum E {
    @Empty A
}

main() {
    return 0
}
// ASSERT: scan "DiagKind": "macro_expect_enum_constructor",
// ASSERT: scan "Message": "expected an enum constructor"
// ASSERT: scan "Errors": 1,
