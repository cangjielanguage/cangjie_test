/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-08
 * @TestCaseName: stdx.contract — 选择性继承：成员前 inherits variable（函数级辅助变量）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.1：成员前 inherits variable 继承父类型该成员上的函数级辅助变量
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 子类重写 deposit，成员前 inherits variable IWallet.checks
 * @Brief: 2. 以子类契约 requires checks >= 0 引用继承的 checks
 * @Expect: 编译通过；checks 取值正确（初值 0），调用通过
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

const LIMIT: Int64 = 100

class MyExc <: Exception {
    init() { super("MyExc") }
}

@Contract[
    invariant [Inv] bal >= 0
    variable base: Int64 = 0
]
interface IWallet {
    @Contract[
        requires [r1] n > 0
        ensures [e1] r: r < LIMIT
        throws [t1] MyExc if n > LIMIT
        variable checks: Int64 = 0
    ]
    func deposit(n: Int64): Int64
}

public class SelVar <: IWallet {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        inherits variable IWallet.checks
        requires [own] checks >= 0
    ]
    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }
}

@Test
class TestSelVar {
    @TestCase
    func inheritedVariableUsable() {
        let acc = SelVar()
        @Expect(acc.deposit(1), 1)
    }
}
