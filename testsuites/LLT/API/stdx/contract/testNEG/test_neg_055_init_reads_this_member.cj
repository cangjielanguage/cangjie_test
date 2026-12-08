/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-055: a `this.`-qualified read of an ordinary member inside an auxiliary
// variable initializer still counts as reading a member (TC-D-09). The dot
// qualifier only exempts *other* receivers.
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan abstract variable initializer may not read ordinary members or call member functions: `size`
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable a: Int64 = this.size
]
public class InitReadThisMember {
    public var size: Int64 = 0
    public init() {}
}

main() {
}
