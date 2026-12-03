// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.macro.cj
// EXEC: %compiler %local %cmp_macro %n.macro.cj
// EXEC: %run_macro %compiler %local %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

import global_func_tilde_modal_macro.*

@RoundTrip
@~local func identity(x: Int64): Int64 { x }

@RoundTrip(@~local func parenthesized(x: Int64): Int64 { x })

@LexGlobal
class Placeholder {}

main(): Int64 {
    let function: (Int64) -> Int64 = identity
    if (lexed(function(41)) == 42 && parenthesized(42) == 42) { 0 } else { 1 }
}
