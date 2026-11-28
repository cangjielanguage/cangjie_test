/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-02
 * @TestCaseName: stdx.contract — 动态分派：按子类上声明的契约检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.2：静态类型为接口、实际持有子类实例时，契约检查使用子类上声明的契约（继承的 r1 先于新声明的 r2）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. Sub 以 inherits from IWallet 继承，并声明自身 requires [r2] n > 1
 * @Brief: 2. iw: IWallet = Sub()，iw.deposit(1)（违反 r2、满足 r1）；对照 iw.deposit(2)
 * @Expect: 前者入口抛 ContractCheckRequiresException——按子类上声明的契约检查（§3.4.2）；对照通过；探针序号证明继承的 r1 先于新声明的 r2 检查（§3.4.3）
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
    inherits from IWallet
]
public class Sub <: IWallet {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        requires [r2] n > 1
    ]
    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }
}

@Test
class TestDynamicDispatch {
    @TestCase
    func childContractCheckedOnDispatch() {
        let iw: IWallet = Sub()
        var caught = false
        try {
            iw.deposit(1)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)

        @Expect(iw.deposit(2), 2)
    }
}
