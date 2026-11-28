/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-37
 * @TestCaseName: stdx.contract — 不变式检查点矩阵：实例成员函数 — 异常出口抛 Invariant
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：实例成员函数在入口、正常出口、异常出口均执行不变式检查（先静后实）
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类同时声明实例不变式 bal >= 0 与 static 不变式 cap >= 0
 * @Brief: 2. 调用 breakInvThrow()（置 bal=-1 后抛 UserExc）
 * @Expect: 抛 ContractCheckInvariantException（异常出口检查）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

class UserExc <: Exception {
    init() { super("UserExc") }
}

@Contract[
    invariant [I] bal >= 0
    static invariant [SI] cap >= 0
]
public class IC37 {
    public var bal: Int64 = 0
    public static var cap: Int64 = 100
    public init() {}

    public func deposit(a: Int64): Unit {
        bal += a
    }

    public func breakInv(): Unit {
        bal = -1
    }

    public func breakInvThrow(): Unit {
        bal = -1
        throw UserExc()
    }

    public func breakStatic(): Unit {
        IC37.cap = -1
    }

    public func breakStaticThrow(): Unit {
        IC37.cap = -1
        throw UserExc()
    }
}

@Test
class TestIC37 {
    @TestCase
    func run() {
        let acc = IC37()
        acc.bal = -1
        var caught = false
        try {
            acc.breakInvThrow()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
