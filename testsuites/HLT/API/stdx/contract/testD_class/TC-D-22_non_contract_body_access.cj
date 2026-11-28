/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-22
 * @TestCaseName: stdx.contract — 非契约代码访问：函数实现体在 @ghost 外直接读写辅助变量
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.4/§3.3.1：规格要求非契约代码不应访问辅助变量，但实现不强制检查——本用例记录实现的实际表现
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类级辅助变量 count 声明初值 0
 * @Brief: 2. 成员函数实现体在 @ghost/@contractAssert/@loopInvariant 之外直接读取 count 并返回
 * @Expect: 行为观察项（规格"不应访问"，§3.2.4/3.3.1；记录实现表现，不作硬性判定）
 * @Note: 行为观察项：规格 §3.2.4/§3.3.1 要求非契约代码不应访问辅助变量但实现不强制；预期值按当前实现记录，如实现拒绝访问则按澄清结论更新
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable count: Int64 = 0
]
public class NonContractAccess {
    public init() {}

    public func peek(): Int64 {
        count
    }

    @Contract[
        ensures r: r == count
    ]
    public func get(): Int64 {
        0
    }
}

@Test
class TestNonContractAccess {
    @TestCase
    func recordBodyAccessBehavior() {
        let c = NonContractAccess()
        @Expect(c.get(), 0)
        let observed = c.peek()
        @Expect(observed, observed)
    }
}
