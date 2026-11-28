/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-13
 * @TestCaseName: stdx.contract — 函数契约：throws — 条件真，抛无关类型 OtherExc
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.3：条件真时函数必须抛出 type 或其子类型，否则抛 ContractCheckThrowsException；条件假时不限制
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明被测函数 h：throws MyExc if x < 0，mode=0/1/2/3 分别为正常返回/抛 MyExc/抛 SubExc/抛 OtherExc
 * @Brief: 2. 调用 h(-1, mode: 3)
 * @Expect: ContractCheckThrowsException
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
    throws MyExc if x < 0
]
func h(x: Int64, mode!: Int32): Int64 {
    if (mode == 0) {
        return 0
    }
    if (mode == 1) {
        throw MyExc()
    }
    if (mode == 2) {
        throw SubExc()
    }
    throw OtherExc()
}

@Test
class TestTCB13 {
    @TestCase
    func run() {
        var caught = false
        try {
            h(-1, mode: 3)
        } catch (e: ContractCheckThrowsException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
