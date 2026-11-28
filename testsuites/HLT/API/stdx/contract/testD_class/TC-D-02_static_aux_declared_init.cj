/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-02
 * @TestCaseName: stdx.contract — 类级辅助变量生命周期：类级 static × 声明初值
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.1：类级 static 辅助变量声明处初值生效
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类前声明 static variable total: Int64 = 0
 * @Brief: 2. 成员契约 ensures r: r == total 引用
 * @Expect: 通过
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    static variable total: Int64 = 0
]
public class StaticAuxInit {
    public init() {}

    @Contract[
        ensures r: r == total
    ]
    public func get(): Int64 {
        0
    }
}

@Test
class TestStaticAuxInit {
    @TestCase
    func staticDeclaredInitVisible() {
        let c = StaticAuxInit()
        @Expect(c.get(), 0)
    }
}
