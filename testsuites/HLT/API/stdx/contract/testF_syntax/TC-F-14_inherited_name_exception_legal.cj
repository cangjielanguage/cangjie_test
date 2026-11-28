/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-F-14
 * @TestCaseName: stdx.contract — 命名规则：重写函数经 inherits 继承父类同名契约（继承例外，合法）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.5：该名称经 inherits requires/ensures/throws 继承时，重写函数可沿用父类契约名（继承例外条款）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 父类成员声明 requires [r1]；子类重写时成员前 inherits requires NameBase2.r1
 * @Brief: 2. 以违反 r1 的输入调用
 * @Expect: 合法（继承例外条款）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public open class NameBase2 {
    public init() {}

    @Contract[
        requires [r1] x > 0
    ]
    public open func f(x: Int64): Unit {
        x
    }
}

@Contract
public class NameSub2 <: NameBase2 {
    public init() {
        super()
    }

    @Contract[
        inherits requires NameBase2.r1
    ]
    public func f(x: Int64): Unit {
        x
    }
}

@Test
class TestInheritedName {
    @TestCase
    func inheritedNameLegalAndEnforced() {
        let s = NameSub2()
        var caught = false
        try {
            s.f(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
