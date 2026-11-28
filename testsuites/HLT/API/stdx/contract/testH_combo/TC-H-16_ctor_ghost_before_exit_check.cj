/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-16
 * @TestCaseName: stdx.contract — 构造函数：@ghost 先于出口不变式与构造契约执行
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2/§3.3.3 组合：构造函数内 @ghost 先于构造出口检查执行，出口不变式与构造 ensures 读到更新后的值
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. Init 类：variable ready（无初值）+ invariant [InvR] ready >= 0
 * @Brief: 2. 构造契约 ensures ready == 1，构造体 @ghost (ready = 1)
 * @Expect: 通过：@ghost 先于出口检查执行，InvR 与 ensures 读到的 ready 均为 1（探针各 1 次）。构造 @ghost 生命周期基线见 TC-D-03
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable ready: Int64
    invariant [InvR] ready >= 0
]
public class Init16 {
    @Contract[
        ensures ready == 1
    ]
    public init() {
        @ghost(
            ready = 1
        )
    }
}

@Test
class TestCtorGhostOrder {
    @TestCase
    func ghostRunsBeforeCtorExitCheck() {
        let obj = Init16()
    }
}
