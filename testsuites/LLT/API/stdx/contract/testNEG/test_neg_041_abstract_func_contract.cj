/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// CT-NEG-041 (positive control): a bodiless member may declare its
// own contract without an enclosing type-level `@Contract`; the declaration is
// validated and left as is. A warning is reported because the declared clauses
// cannot be enforced without contract metadata.
// EXEC-PIPE-0: %compiler %import-cangjie-stdx %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan-not core dumped
import stdx.contract.macros.*

const LIMIT: Int64 = 10

class MyExc <: Exception {
    init() {
        super("MyExc")
    }
}

interface Neg041AbstractFunc {
    @Contract [
        requires x > 0
        ensures r: r >= 0
        throws MyExc if x > LIMIT
    ]
    func f(x: Int64): Int64
}

main() {
}
