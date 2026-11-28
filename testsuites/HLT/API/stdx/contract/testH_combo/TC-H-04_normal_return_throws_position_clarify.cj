/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-04
 * @TestCaseName: stdx.contract — 澄清项：正常返回但 throws 条件真且 ensures 违反时，核对位置规格未定义
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 未定义的交叉点：正常出口顺序仅规定不变式→ensures，未规定正常返回时 throws 核对的位置与优先级
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. normalButThrows 契约：ensures [E4] r > 0 + throws [T3] MyExc if flag，恒返回 0
 * @Brief: 2. normalButThrows(true)：正常返回 + T3 真 + E4 违反
 * @Expect: 澄清项：§3.3.2 只规定正常出口"不变式→ensures"，未规定正常返回时 throws 核对的位置。记录实际抛出的异常（ThrowsException / EnsuresException）及两者探针情况，确认后固化
 * @Note: 规格澄清项：§3.3.2 只规定正常出口不变式→ensures，未规定正常返回时 throws 核对位置。本用例记录实际行为，澄清后固化
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

class MyExc <: Exception {
    init() { super("MyExc") }
}

@Contract[
    ensures [E4] r: r > 0
    throws [T3] MyExc if flag
]
func normalButThrows(flag: Bool): Int64 {
    0
}

@Test
class TestNormalButThrows {
    @TestCase
    func recordWhichExceptionFirst() {
        var sawThrows = false
        var sawEnsures = false
        try {
            normalButThrows(true)
        } catch (e: ContractCheckThrowsException) {
            sawThrows = true
        } catch (e: ContractCheckEnsuresException) {
            sawEnsures = true
        }
        @Expect(sawThrows || sawEnsures, true)
    }
}
