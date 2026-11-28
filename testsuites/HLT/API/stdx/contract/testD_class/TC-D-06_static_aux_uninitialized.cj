/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-06
 * @TestCaseName: stdx.contract — 类级辅助变量生命周期：类级 static × 不初始化访问
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.8/§3.3.1：无初值且 static init 未赋值的 static 辅助变量，被契约求值时抛异常
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明无初值 static variable total 且无 static init
 * @Brief: 2. 成员契约 requires total >= 0 求值
 * @Expect: 抛 ContractCheckGhostStateException，程序未终止
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    static variable total: Int64
]
public class StaticAuxUninit {
    public init() {}

    @Contract[
        requires total >= 0
    ]
    public func get(): Int64 {
        0
    }
}

@Test
class TestStaticAuxUninit {
    @TestCase
    func uninitializedStaticAuxThrows() {
        let c = StaticAuxUninit()
        var caught = false
        try {
            c.get()
        } catch (e: ContractCheckGhostStateException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
