/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-057: the contract clauses of a static member function may not reference
// an instance auxiliary variable (TC-D-15); the macro must report the offending
// clause instead of leaving it to the compiler.
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan instance auxiliary variable `x` cannot be accessed from a static member function contract
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Int64 = 1
]
public class StaticContractInstAux {
    public init() {}

    @Contract[
        requires x > 0
    ]
    public static func check(): Int64 {
        1
    }
}

main() {
}
