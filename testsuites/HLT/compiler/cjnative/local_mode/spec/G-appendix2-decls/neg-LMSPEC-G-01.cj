/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan unexpected modal type here

// neg-LMSPEC-G-01: A struct member variable declared with a modal type is rejected
// Intent: Struct instance member variable declarations take data types, so a modal type (String @ local!) at that position must be rejected. A regression that accepts the modal member type turns this case red.
// Steps:
//   1. Declare: the data-type-only rule at the struct member variable type position.
//   2. Trigger: struct S { var x: String @ local!; init() { } } beside main.
//   3. Assert: compile-time rejection anchored on `unexpected modal type here` (parse stage).
// Note: rejection moved from sema stage to parse stage (parse_unexpected_modal_type) on latest nightly; polarity unchanged.

struct S {
    var x: String @ local!
    init() { }
}
main(): Int64 { 0 }
