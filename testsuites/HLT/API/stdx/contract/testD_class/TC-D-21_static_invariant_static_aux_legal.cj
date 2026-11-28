/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-21
 * @TestCaseName: stdx.contract — 可见名称：static 不变式引用 static 辅助变量（合法）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：static invariant 可引用 static 辅助变量并在成员函数入口/出口检查
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类级 static variable total = 0 与 static invariant [SI] total >= 0
 * @Brief: 2. 实例方法 @ghost (total = -1) 后正常返回，出口应拦截
 * @Expect: 合法
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    static variable total: Int64 = 0
    static invariant [SI] total >= 0
]
public class StaticInvStaticAux {
    public init() {}

    public func good(): Int64 {
        0
    }

    public func bad(): Unit {
        @ghost (
            total = -1
        )
    }
}

@Test
class TestStaticInvStaticAux {
    @TestCase
    func staticInvariantEnforced() {
        let c = StaticInvStaticAux()
        @Expect(c.good(), 0)

        var caught = false
        try {
            c.bad()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)

    }
}
