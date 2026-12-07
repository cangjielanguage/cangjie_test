/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// COV-037: an `inherits` clause resolves its target directly, so a target type
// without registered contract metadata reports the metadata diagnostic.
// (Bodiless member contracts are accepted, so the old
// "function without a body" diagnostic is gone.)
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan parent contract metadata is unavailable for `CovInhIface`
// ASSERT: scan-not core dumped
import stdx.contract.macros.*

interface CovInhIface {
    func f(x: Int64): Int64
}

@Contract [
    inherits requires CovInhIface.f
]
func covInheritWithoutOwner(x: Int64): Int64 {
    x
}
