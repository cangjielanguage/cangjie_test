/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-056: a `this.`-qualified call of an ordinary member function inside an
// auxiliary variable initializer still counts as reading a member (TC-D-10).
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan abstract variable initializer may not read ordinary members or call member functions: `calc`
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable a: Int64 = this.calc()
]
public class InitCallThisMember {
    public init() {}

    public func calc(): Int64 {
        1
    }
}

main() {
}
