/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-27
 * @TestCaseName: stdx.contract — 函数契约：函数级辅助变量 × 不初始化访问
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.8：访问未初始化的辅助变量抛 ContractCheckGhostStateException
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明无初值 variable v 且函数体无 @ghost
 * @Brief: 2. requires v >= 0 在入口求值时访问未初始化的 v
 * @Expect: 抛 ContractCheckGhostStateException
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable v: Int64
    requires v >= 0
]
func fu(): Int64 {
    0
}

@Test
class TestFuncAuxUninit {
    @TestCase
    func uninitializedAuxThrows() {
        var caught = false
        try {
            fu()
        } catch (e: ContractCheckGhostStateException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
