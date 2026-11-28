/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-F-09
 * @TestCaseName: stdx.contract — 关键字二义：无括号写法（弱断言）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.5：无括号写法可能产生二义，规格仅保证括号消歧；本用例记录实现的实际解析行为
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明 §3.1.5 原例：requires 0 > requires && ensures > 0，参数名 requires/ensures
 * @Brief: 2. 分别以 (requires=-1, ensures=1)（条件真）与 (requires=1, ensures=1)（条件假）调用
 * @Expect: 弱断言（实现相关）：编译通过且语义正确，或编译诊断；记录实现行为，不判定失败
 * @Note: 弱断言（实现相关，§3.1.5）：规格只保证括号消歧；本用例按当前实现记录无括号写法行为，不判定失败
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    requires 0 > requires && ensures > 0
]
func fAmb(requires: Int64, ensures: Int64): Int64 {
    requires
}

@Test
class TestNoParen {
    @TestCase
    func recordNoParenBehavior() {
        @Expect(fAmb(-1, 1), -1)

        var caught = false
        try {
            fAmb(1, 1)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
