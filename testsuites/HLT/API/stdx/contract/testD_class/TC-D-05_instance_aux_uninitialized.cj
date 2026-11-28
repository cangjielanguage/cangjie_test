/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-05
 * @TestCaseName: stdx.contract — 类级辅助变量生命周期：类级实例 × 不初始化访问
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.8/§3.3.1：无初值且构造函数未赋值的辅助变量，被成员契约求值时抛 ContractCheckGhostStateException
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明无初值 variable count 且构造函数无 @ghost
 * @Brief: 2. 成员契约 requires count >= 0，首个成员函数入口求值
 * @Expect: 抛 ContractCheckGhostStateException，程序未终止
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable count: Int64
]
public class InstAuxUninit {
    public init() {}

    @Contract[
        requires count >= 0
    ]
    public func get(): Int64 {
        0
    }
}

@Test
class TestInstAuxUninit {
    @TestCase
    func uninitializedAuxThrows() {
        let c = InstAuxUninit()
        var caught = false
        try {
            c.get()
        } catch (e: ContractCheckGhostStateException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
