/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-07
 * @TestCaseName: stdx.contract — 函数契约：ensures — 抛 UserExc（返回值本应为 -1，违反侧）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.2：ensures 仅在正常返回时检查；异常退出不检查后置条件
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明被测函数 g：ensures r: r > 0，fail=true 时函数体抛 UserExc
 * @Brief: 2. 调用 g(-1, fail=true)
 * @Expect: 契约仍不检查（§3.2.2），UserExc 传播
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
    ensures r: r > 0
]
func g(n: Int64, fail!: Bool): Int64 {
    if (fail) {
        throw UserExc()
    }
    n
}

@Test
class TestTCB07 {
    @TestCase
    func run() {
        var caught = false
        try {
            g(-1, fail: true)
        } catch (e: UserExc) {
            caught = true
        }
        @Expect(caught, true)
    }
}
