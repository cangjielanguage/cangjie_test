/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan cannot convert an integer literal

// neg-LMSPEC-C-25: An exclave block's tail expression of mismatched data type is rejected
// Intent: Pin that the tail expression's type must be a subtype of the function's return type — an Int64 tail against a K2 @local! return fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: tailBad(sink: K2 @local!): K2 @local! with exclave { 42 }.
//   2. Trigger: the function itself, compiled.
//   3. Assert: compile must fail, scan "cannot convert an integer literal".

class K2 {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

func tailBad(sink: K2 @local!): K2 @local! {
    exclave {
        42
    }
}

main(): Int64 { 0 }
