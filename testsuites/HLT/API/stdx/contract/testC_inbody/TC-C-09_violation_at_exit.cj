/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-C-09
 * @TestCaseName: stdx.contract — 循环不变式违反轮次：退出检查时违反
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.2：while 退出时仍执行不变式检查
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. while 循环，a.size=3，不变式 i >= 0 && i <= a.size
 * @Brief: 2. 末轮体内将 i 置为 a.size+1=4，随后条件为假退出
 * @Expect: 退出检查时 4 <= 3 为 false，退出时抛出
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

func sumExit(a: Array<Int64>): Int64 {
    var s: Int64 = 0
    var i: Int64 = 0
    @loopInvariant[
        i >= 0
        i <= a.size
    ]
    (while (i < a.size) {
        s += a[i]
        i += 1
        if (i == 3) {
            i = 4
        }
    })
    s
}

@Test
class TestExitViolation {
    @TestCase
    func violationAtExit() {
        let a: Array<Int64> = [1, 2, 3]
        var caught = false
        try {
            sumExit(a)
        } catch (e: ContractCheckLoopInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
