/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-32
 * @TestCaseName: stdx.contract — 不变式可见性过滤：on_private × 检查（privOp()）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 可见性过滤规则：private 成员在检查范围内。设计的统一构造（字段直改构造违反状态后调用目标成员）受仓颉 private 成员类外不可见的限制，改由类内 public 包装方法承载对 private 目标成员的调用，测试点与预期观测保持不变
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明选择器为 on_private 的实例不变式 bal >= 0（类含 public/protected/package/private 四个成员）
 * @Brief: 2. 类内 public 包装方法 triggerPriv：入口状态合法，体内字段直改 bal = -1 构造违反状态后调用 private 成员 privOp
 * @Brief: 3. on_private 检查范围含 private，privOp 入口即抛 ContractCheckInvariantException；privRan 标记观测方法体未执行
 * @Expect: 入口抛 ContractCheckInvariantException，方法体未执行
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var privRan: Int64 = 0

@Contract[
    on_private invariant [I] bal >= 0
]
public class VisTCD32 {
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
        privRan += 1
        bal += 3
    }

    // 类内包装入口（public 受检）：入口合法 → 字段直改构造违反 → 调用 private 目标成员
    public func triggerPriv(): Unit {
        bal = -1
        privOp()
    }
}

@Test
class TestVisTCD32 {
    @TestCase
    func run() {
        var acc = VisTCD32()
        privRan = 0
        var caught = false
        try {
            acc.triggerPriv()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(privRan, 0)
    }
}
