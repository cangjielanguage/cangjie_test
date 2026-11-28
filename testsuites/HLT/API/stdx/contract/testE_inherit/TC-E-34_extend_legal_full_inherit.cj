/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-34
 * @TestCaseName: stdx.contract — extend：合法全继承路径（接口仅含成员契约）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.5：I2 仅含成员契约、无不变式与类级辅助变量时，extend A <: I2 全继承合法且生效
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. I34 成员声明 requires [r1] x > 0；extend A34 <: I34 且 inherits from I34
 * @Brief: 2. 以 x=0 调用（违反继承的 r1）
 * @Expect: 编译通过；违反 I2 成员契约 → 抛对应契约异常
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

public class A34 {
    public init() {}
}

@Contract
public interface I34 {
    @Contract[
        requires [r1] x > 0
    ]
    func foo(x: Int64): Unit
}

@Contract[
    inherits from I34
]
extend A34 <: I34 {
    public func foo(x: Int64): Unit {
        x
    }
}

@Test
class TestExtendLegal {
    @TestCase
    func extendFullInheritEffective() {
        let a = A34()
        var caught = false
        try {
            a.foo(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
