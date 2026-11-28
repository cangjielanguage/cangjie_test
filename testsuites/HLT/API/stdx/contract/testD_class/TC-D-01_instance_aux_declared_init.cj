/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-01
 * @TestCaseName: stdx.contract — 类级辅助变量生命周期：类级实例 × 声明初值
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.1：类级实例辅助变量声明处初值生效，成员契约可引用
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类前声明 variable count: Int64 = 0
 * @Brief: 2. 成员契约 ensures r: r == count 引用初值
 * @Expect: 通过，值正确
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable count: Int64 = 0
]
public class InstAuxInit {
    public init() {}

    @Contract[
        ensures r: r == count
    ]
    public func get(): Int64 {
        0
    }
}

@Test
class TestInstAuxInit {
    @TestCase
    func declaredInitVisible() {
        let c = InstAuxInit()
        @Expect(c.get(), 0)
    }
}
