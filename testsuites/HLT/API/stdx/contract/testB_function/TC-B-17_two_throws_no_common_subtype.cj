/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-17
 * @TestCaseName: stdx.contract — 函数契约：多 throws 无公共子类型，检查必失败
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.3：两条 throws 条件同时为真且无公共子类型时，抛出的异常无法同时满足两条契约，检查一定失败
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明 throws E1 if x >= 0 与 throws E2 if y >= 0（E1/E2 无继承关系）
 * @Brief: 2. 调用 (1,1) 双条件同真，函数抛 E1
 * @Expect: 必抛 ContractCheckThrowsException（无公共子类型，检查一定失败）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

open class MyExc <: Exception {
    init() { super("MyExc") }
}
class SubExc <: MyExc {
    init() { super() }
}
class OtherExc <: Exception {
    init() { super("OtherExc") }
}
class UserExc <: Exception {
    init() { super("UserExc") }
}

class E1 <: Exception {
    init() { super("E1") }
}
class E2 <: Exception {
    init() { super("E2") }
}

@Contract[
    throws E1 if x >= 0
    throws E2 if y >= 0
]
func checkBoth(x: Int64, y: Int64): Unit {
    throw E1()
}

@Test
class TestNoCommonSubtype {
    @TestCase
    func twoTrueConditionsAlwaysFail() {
        var caught = false
        try {
            checkBoth(1, 1)
        } catch (e: ContractCheckThrowsException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
