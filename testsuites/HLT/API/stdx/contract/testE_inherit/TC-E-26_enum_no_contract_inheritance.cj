/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-26
 * @TestCaseName: stdx.contract — enum 路径：实现带契约接口不继承任何契约
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.2：enum 实现带契约接口时不继承不变式与成员契约，构造违反场景均不触发检查
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. enum CoinD 实现带 invariant [Inv] 与成员 requires [r1] 的接口（无类级辅助变量）
 * @Brief: 2. 执行违反构造：deposit(0)（违反 r1）
 * @Expect: 三组均不抛契约异常（§3.1.2 不继承 invariant/requires/ensures/throws）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    invariant [Inv] bal >= 0
]
interface ICoin {
    @Contract[
        requires [r1] n > 0
    ]
    func deposit(n: Int64): Int64
}

public enum CoinD <: ICoin {
    Head | Tail;

    public func deposit(n: Int64): Int64 {
        n
    }
}

@Test
class TestEnumNoInherit {
    @TestCase
    func enumDoesNotInheritContracts() {
        let c = CoinD.Head
        @Expect(c.deposit(0), 0)
        @Expect(c.deposit(-1), -1)
    }
}
