/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-09
 * @TestCaseName: stdx.contract — 重命名继承：类级不变式重命名
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.1：inherits <new> = <T>.<name> 继承并重命名，效果等价于以新名声明；新名登记后可再被继承
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类级 inherits invariant Inv2 = IWallet.Inv；bal=-1 后调用成员
 * @Expect: 抛 ContractCheckInvariantException；新名 Inv2 已登记（下级可 inherits invariant Inv2 再继承）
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

@Contract[
    inherits invariant Inv2 = IWallet.Inv
]
public class Ren09 <: IWallet {
    public var bal: Int64 = 0
    public init() {}

    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }
}

@Test
class TestRen09 {
    @TestCase
    func renamedInvariantEnforced() {
        let acc = Ren09()
        acc.bal = -1
        var caught = false
        try {
            acc.deposit(1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
