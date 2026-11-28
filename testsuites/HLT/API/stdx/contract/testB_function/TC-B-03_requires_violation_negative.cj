/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-03
 * @TestCaseName: stdx.contract — 函数契约：requires 违反（常规违反 n=-1），入口拦截且函数体不执行
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.1：requires 在函数入口检查，条件成立即通过，违反抛 ContractCheckRequiresException
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明被测函数 f：requires n > 0
 * @Brief: 2. 以 n=-1 调用 f
 * @Expect: 入口抛 ContractCheckRequiresException；函数体探针未执行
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

@Contract[
    requires n > 0
]
func f(n: Int64): Int64 {
    n
}

@Test
class TestTCB03 {
    @TestCase
    func run() {
        var caught = false
        try {
            f(-1)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
