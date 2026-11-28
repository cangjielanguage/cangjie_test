/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-03
 * @TestCaseName: stdx.contract — 默认不继承：父契约不生效，类级辅助变量仍自动继承
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.1：未写 inherits from 时父类型成员契约/不变式不生效；类级辅助变量总是被继承（§3.4.1）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 子类实现 IWallet 但不写 inherits from，执行三组违反
 * @Brief: 2. 另以子类自身契约引用 base 验证辅助变量自动继承
 * @Expect: 三组违反均不抛契约异常（父契约未生效）；类级辅助变量仍自动继承（§3.4.1）——子类契约引用 base 编译通过且取值正确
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

public class DwPlain <: IWallet {
    public var bal: Int64 = 0
    public init() {}

    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }

    @Contract[
        requires [own] base >= 0
    ]
    public func probeBase(): Int64 {
        base
    }
}

@Test
class TestNoInherit {
    @TestCase
    func parentContractsNotInherited() {
        let plain = DwPlain()
        @Expect(plain.deposit(0), 0)
        plain.bal = LIMIT
        @Expect(plain.deposit(1), LIMIT + 1)
        plain.bal = -1
        @Expect(plain.deposit(1), 0)
        @Expect(plain.probeBase(), 0)
    }
}
