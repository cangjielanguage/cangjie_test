/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-51
 * @TestCaseName: stdx.contract — 检查顺序：异常出口不变式先于 throws 检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 异常出口顺序：不变式（先静后实）→ throws
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类不变式 bal >= 0 + 成员契约 throws MyExc if x < 0
 * @Brief: 2. breakInvThrow()：不变式违反且抛出的是 UserExc 而非 MyExc
 * @Expect: 先抛 ContractCheckInvariantException（不变式先于 throws 检查）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

class UserExc <: Exception {
    init() { super("UserExc") }
}

class MyExc <: Exception {
    init() { super("MyExc") }
}

@Contract[
    invariant [I] bal >= 0
]
public class OrderThrows {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        throws MyExc if x < 0
    ]
    public func breakInvThrow(x: Int64): Unit {
        bal = -1
        throw UserExc()
    }
}

@Test
class TestOrderThrows {
    @TestCase
    func invariantCheckedBeforeThrows() {
        let acc = OrderThrows()
        var caught = false
        try {
            acc.breakInvThrow(-1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
