// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: err1.cj ok1.cj
// EXEC-PIPE-1: %compiler %cmp_opt err1.cj %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt %f err1.cj -o %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt ok1.cj %f -o %output
// ASSERT: scan import 'std.ast' to use the 'quote' expression

main() {
    let tokens = quote(x)
    println(tokens.size)
}
