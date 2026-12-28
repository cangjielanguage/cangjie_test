// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: tokens_facade.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt tokens_facade.cj -o facade.%middle
// EXEC: %compiler %cmp_opt %f facade.%middle -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 1

import facade as ast

main() {
    let tokens: ast.Tokens = quote(x)
    println(tokens.size)
}
