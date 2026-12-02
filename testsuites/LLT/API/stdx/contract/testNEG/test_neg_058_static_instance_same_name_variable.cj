/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-058: an instance and a static auxiliary variable may not share a name:
// both clauses generate the same `_abs_` storage name, so a dedicated collision
// diagnostic must replace the generic duplicate-name report (TC-D-54).
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan abstract variable name `x` collides with the storage of another `variable` clause
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Int64 = 0
    static variable x: Int64 = 1
]
public class StaticInstSameName {
    public init() {}
}

main() {
}
