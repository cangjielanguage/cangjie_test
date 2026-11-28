/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-C-14
 * @TestCaseName: stdx.contract — @ghost 执行位置：条件分支内未执行时辅助变量保持未初始化
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.3：@ghost 执行到才更新辅助变量；未执行到的分支后访问未初始化变量触发异常
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 函数级辅助变量 v，if 分支内 @ghost (v = 1)，其后 @contractAssert(v == 1)
 * @Brief: 2. 分 cond=true / cond=false 两种输入调用
 * @Expect: cond=false → ContractCheckGhostStateException（@ghost 未执行到）；cond=true → 通过
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable v: Int64
]
func ghostBranch(cond!: Bool): Unit {
    if (cond) {
        @ghost (
            v = 1
        )
    }
    @contractAssert(v == 1)
}

@Test
class TestGhostPosition {
    @TestCase
    func ghostExecutedOrNotByBranch() {
        var caught = false
        try {
            ghostBranch(cond: false)
        } catch (e: ContractCheckGhostStateException) {
            caught = true
        }
        @Expect(caught, true)

        ghostBranch(cond: true)
    }
}
