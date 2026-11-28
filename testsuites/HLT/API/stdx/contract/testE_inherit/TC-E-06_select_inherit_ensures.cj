/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-06
 * @TestCaseName: stdx.contract — 选择性继承：成员前只继承 ensures
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.1：以 inherits <子句> <T>.<name> 选择性继承单一契约，效果等价于在本类型/成员上声明
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 子类（统一实现 deposit 为 bal += n; return bal，父类型 IWallet 已有对应命名契约）
 * @Brief: 2. 成员前 inherits ensures IWallet.e1；预置 bal=LIMIT 后 deposit(1)
 * @Expect: 出口抛 ContractCheckEnsuresException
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
public class Sel06 <: IWallet {

    public var bal: Int64 = 0
    public init() {}

    @Contract[
        inherits ensures IWallet.e1
    ]
    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }
}


@Test
class TestSel06 {
    @TestCase
    func run() {
        let acc = Sel06()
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
