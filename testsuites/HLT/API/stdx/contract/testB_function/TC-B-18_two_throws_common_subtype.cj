/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-18
 * @TestCaseName: stdx.contract — 函数契约：多 throws 存在公共子类型，抛公共子类通过
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.3：两条 throws 同真且存在公共子类型时，抛出的公共子类型同时满足两条契约
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明 throws E1 if x >= 0 与 throws SubE1 if y >= 0（SubE1 <: E1）
 * @Brief: 2. 调用 (1,1)，函数抛 SubE1
 * @Expect: 通过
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

open class E1 <: Exception {
    init() { super("E1") }
}
class SubE1 <: E1 {
    init() { super() }
}

@Contract[
    throws E1 if x >= 0
    throws SubE1 if y >= 0
]
func checkCommon(x: Int64, y: Int64): Unit {
    throw SubE1()
}

@Test
class TestCommonSubtype {
    @TestCase
    func commonSubtypeSatisfiesBoth() {
        var caught = false
        try {
            checkCommon(1, 1)
        } catch (e: SubE1) {
            caught = true
        }
        @Expect(caught, true)
    }
}
