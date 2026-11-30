/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-30
 * @TestCaseName: stdx.contract — 不变式可见性过滤：缺省 × 不检查（privOp()）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 可见性过滤规则：private 成员不在缺省选择器检查范围。设计的统一构造（字段直改构造违反状态后调用目标成员）受仓颉 private 成员类外不可见的限制，改由类内 public 包装方法承载对 private 目标成员的调用，测试点与预期观测保持不变
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明选择器为 缺省（无选择器） 的实例不变式 bal >= 0（类含 public/protected/package/private 四个成员）
 * @Brief: 2. 类内 public 包装方法 triggerPriv：入口状态合法，体内字段直改 bal = -1 构造违反状态后调用 private 成员 privOp，随后恢复 bal = 0 正常返回
 * @Brief: 3. 若缺省选择器错误地检查 private 成员，privOp 入口/出口将抛 ContractCheckInvariantException 使用例失败；privRan 标记观测方法体是否正常执行
 * @Expect: 不抛异常，方法正常执行（private 成员不在缺省选择器的检查范围）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var privRan: Int64 = 0

@Contract[
    invariant [I] bal >= 0
]
public class VisTCD30 {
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
        bal = -1
    }

    // 类内包装入口（public 受检）：入口合法 → 字段直改构造违反 → 调用 private 目标成员 → 恢复合法
    public func triggerPriv(): Unit {
        bal = -1
        privOp()
        bal = 0
    }
}

@Test
class TestVisTCD30 {
    @TestCase
    func run() {
        var acc = VisTCD30()
        privRan = 0
        acc.triggerPriv()
        @Expect(privRan, 1)
        @Expect(acc.bal, 0)
    }
}
