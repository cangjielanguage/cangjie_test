// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: private_facade.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt private_facade.cj -o hidden.%middle
// EXEC-PIPE-1: %compiler %cmp_opt %f hidden.%middle -o %output 2>&1 | compare %f
// ASSERT: scan import 'std.ast' to use the 'quote' expression

import hidden

main() {
    println(hidden.size(quote(x)))
}
