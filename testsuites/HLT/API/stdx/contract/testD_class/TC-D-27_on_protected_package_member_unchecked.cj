/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-27
 * @TestCaseName: stdx.contract — 不变式可见性过滤：on_protected × 不检查（pkgOp()）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 可见性过滤规则：package 成员不在 on_protected 检查范围。统一构造：字段直改 bal=-1 绕过检查点构造违反状态后调用目标成员
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明选择器为 on_protected 的实例不变式 bal >= 0（类含 public/protected/package/private 四个成员）
 * @Brief: 2. Account(0) 后字段直改 acc.bal = -1（字段赋值不触发不变式检查）
 * @Brief: 3. 调用 pkgOp()
 * @Expect: 不抛异常，方法正常执行（package 成员不在 on_protected 的检查范围）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    on_protected invariant [I] bal >= 0
]
public class VisTCD27 {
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
class TestVisTCD27 {
    @TestCase
    func run() {
        var acc = VisTCD27()
        acc.bal = -1
        acc.pkgOp()
        @Expect(acc.bal, 1)
    }
}
