/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-F-12
 * @TestCaseName: stdx.contract — 命名规则：同一函数不同种契约同名（合法）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.5：同一函数声明上不同种契约可以使用相同命名
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明 requires [c1] x > 0 与 ensures [c1] r: r >= 0（同名不同种）
 * @Brief: 2. 分别构造违反验证两子句均生效
 * @Expect: 合法
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    requires [c1] x > 0
    ensures [c1] r: r >= 0
]
func sameNameDiffKind(x: Int64): Int64 {
    x
}

@Test
class TestDiffKindSameName {
    @TestCase
    func bothClausesEnforced() {
        var caught = false
        try {
            sameNameDiffKind(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)

        caught = false
        try {
            sameNameDiffKind(1)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, false)
    }
}
