/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-CLS-037: dot-qualified spellings such as `this.size` and `C37.newValue()`
// still denote members of the type under construction, even when the receiver
// and the dot are separated by a line break, so an auxiliary-variable
// initializer must reject them exactly like the bare spellings.
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan may not read ordinary members or call member functions: `size`
// ASSERT: scan may not read ordinary members or call member functions: `newValue`
// ASSERT: scan may not read ordinary members or call member functions: `sizeBeforeDot`
// ASSERT: scan may not read ordinary members or call member functions: `sizeAfterDot`
// ASSERT: scan may not read ordinary members or call member functions: `newValueBeforeDot`
// ASSERT: scan may not read ordinary members or call member functions: `newValueAfterDot`
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable a: Int64 = this.size
    variable b: Int64 = C37.newValue()
    variable c: Int64 = this
        .sizeBeforeDot
    variable d: Int64 = this.
        sizeAfterDot
    variable e: Int64 = C37
        .newValueBeforeDot()
    variable f: Int64 = C37.
        newValueAfterDot()
]
class C37 {
    var size: Int64 = 1
    var sizeBeforeDot: Int64 = 2
    var sizeAfterDot: Int64 = 3
    static func newValue(): Int64 {
        5
    }
    static func newValueBeforeDot(): Int64 {
        6
    }
    static func newValueAfterDot(): Int64 {
        7
    }
}

main() {
}
