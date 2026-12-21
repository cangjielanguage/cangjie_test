/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// CT-CLS-027: the auxiliary variable expands to a mutable property, which an enum cannot inherit.
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %diag_json %f -o %output 2>&1 | compare %f

import stdx.contract.macros.*

@Contract[
    variable v: Int64 = 1
    invariant [C27] v >= 0
]
interface ClsVarI {
    func touch(): Int64
}

enum ClsColor <: ClsVarI {
    Red | Green

    public func touch(): Int64 {
        1
    }
}

main() {
    println("unreachable")
}

// ASSERT: scan-1 sema_interface_is_not_extendable
// ASSERT: scan "Errors": 1
