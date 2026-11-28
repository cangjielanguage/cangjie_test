/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-25
 * @TestCaseName: stdx.contract — 不变式可见性过滤：on_protected × 检查（deposit(1)）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 可见性过滤规则：public 成员在检查范围内。统一构造：字段直改 bal=-1 绕过检查点构造违反状态后调用目标成员
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明选择器为 on_protected 的实例不变式 bal >= 0（类含 public/protected/package/private 四个成员）
 * @Brief: 2. Account(0) 后字段直改 acc.bal = -1（字段赋值不触发不变式检查）
 * @Brief: 3. 调用 deposit(1)
 * @Expect: 入口抛 ContractCheckInvariantException，方法体未执行
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    on_protected invariant [I] bal >= 0
]
public class VisTCD25 {
    public var bal: Int64 = 0
    public init() {}

    public func deposit(a: Int64): Unit {
        bal += a
    }

    protected func protOp(): Unit {
        bal += 1
    }

    func pkgOp(): Unit {
        bal += 2
    }

    private func privOp(): Unit {
        bal += 3
    }
}

@Test
class TestVisTCD25 {
    @TestCase
    func run() {
        var acc = VisTCD25()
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
