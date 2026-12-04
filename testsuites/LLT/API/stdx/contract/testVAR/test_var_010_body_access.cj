/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-VAR-010: an ordinary body statement may not read/write a function-level
// auxiliary variable. The auxiliary rewrite is confined to the generated
// contract gate blocks, so `w` is not visible in the body and the compiler
// reports an undeclared identifier.
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan undeclared identifier 'w'
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable w: Int64 = 0
    ensures w == 1
]
func varBodyWrite(): Unit {
    w = 1
}

main() {
    varBodyWrite()
}
