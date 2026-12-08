/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-INH-056: an extend implements the parent's members too, so the inherited
// contract must be renamed to the extend member's parameter names by position,
// exactly like a class implementor.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

@Contract []
interface InhExtParamIface {
    @Contract [
        requires n >= 0
    ]
    func take(n: Int64): Int64
}

@Contract [
    inherits from InhExtParamIface
]
extend Int64 <: InhExtParamIface {
    // Renamed from `n` to `x`: the inherited clause must bind by position.
    public func take(x: Int64): Int64 {
        x
    }
}

@Test
class Test {
    @TestCase
    func testInh056ExtendParamRename() {
        var caught = false
        try {
            5.take(-1)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(5.take(5), 5)
    }
}
