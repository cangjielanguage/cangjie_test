/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-01
 * @TestCaseName: stdx.contract — 全继承：接口父类型三组违反全部生效（open 父类复验等价）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.1/§3.4.2：inherits from 继承父类型不变式与成员契约；父类型为接口或 open 父类行为等价（§3.4.1 同一规则），以 Dw2 复验一组
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. Dw 以 inherits from IWallet 全继承（r1/e1/t1/Inv）
 * @Brief: 2. (a) deposit(0) 违反继承的 requires [r1]
 * @Brief: 3. (b) 预置 bal=LIMIT 后 deposit(1)：返回 LIMIT+1 违反继承的 ensures [e1]
 * @Brief: 4. (c) 字段直改 bal=-1 后 deposit(1)：违反继承的 invariant [Inv]
 * @Brief: 5. 以 Dw2（open 父类 Pw）复验 (c) 一组
 * @Expect: (a) 入口抛 ContractCheckRequiresException；(b) 出口抛 ContractCheckEnsuresException；(c) 入口抛 ContractCheckInvariantException；Dw2 复验同；探针证明父类型契约在子类实例的检查点被求值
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
public class Dw <: IWallet {
    public var bal: Int64 = 0
    public init() {}

    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }
}

@Contract[
    invariant [Inv] bal >= 0
]
public open class Pw {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        requires [r1] n > 0
        ensures [e1] r: r < LIMIT
        throws [t1] MyExc if n > LIMIT
        variable checks: Int64 = 0
    ]
    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }
}

@Contract[
    inherits from Pw
]
public class Dw2 <: Pw {
    public init() {
        super()
    }
}

@Test
class TestFullInherit {
    @TestCase
    func threeViolationsEnforced() {
        // (a) 违反继承的 requires [r1]
        let dw = Dw()
        var caught = false
        try {
            dw.deposit(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)

        // (b) 违反继承的 ensures [e1]
        dw.bal = LIMIT
        caught = false
        try {
            dw.deposit(1)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)

        // (c) 违反继承的 invariant [Inv]
        dw.bal = -1
        caught = false
        try {
            dw.deposit(1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)

        // Dw2（open 父类）复验 (c)
        let dw2 = Dw2()
        dw2.bal = -1
        caught = false
        try {
            dw2.deposit(1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
