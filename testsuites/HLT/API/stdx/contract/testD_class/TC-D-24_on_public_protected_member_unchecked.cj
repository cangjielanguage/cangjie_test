/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-24
 * @TestCaseName: stdx.contract — 不变式可见性过滤：on_public × 不检查（protOp()）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 可见性过滤规则：protected 成员不在 on_public 检查范围。统一构造：字段直改 bal=-1 绕过检查点构造违反状态后调用目标成员
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明选择器为 on_public 的实例不变式 bal >= 0（类含 public/protected/package/private 四个成员）
 * @Brief: 2. Account(0) 后字段直改 acc.bal = -1（字段赋值不触发不变式检查）
 * @Brief: 3. 调用 protOp()
 * @Expect: 不抛异常，方法正常执行（protected 成员不在 on_public 的检查范围）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    on_public invariant [I] bal >= 0
]
public class VisTCD24 {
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
class TestVisTCD24 {
    @TestCase
    func run() {
        var acc = VisTCD24()
        acc.bal = -1
        acc.protOp()
        @Expect(acc.bal, 0)
    }
}
