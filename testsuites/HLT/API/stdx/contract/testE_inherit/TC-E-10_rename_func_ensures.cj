/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-10
 * @TestCaseName: stdx.contract — 重命名继承：函数级 ensures 重命名
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.1：inherits <new> = <T>.<name> 继承并重命名，效果等价于以新名声明；新名登记后可再被继承
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 成员前 inherits ensures e2 = IWallet.e1；预置 bal=LIMIT 后 deposit(1)
 * @Expect: 抛 ContractCheckEnsuresException；命名空间独立（e2 与 e1 不构成重名）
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

public class Ren10 <: IWallet {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        inherits ensures e2 = IWallet.e1
    ]
    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }
}

@Test
class TestRen10 {
    @TestCase
    func renamedEnsuresEnforced() {
        let acc = Ren10()
        acc.bal = LIMIT
        var caught = false
        try {
            acc.deposit(1)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
