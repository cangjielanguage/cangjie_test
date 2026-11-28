/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-C-11
 * @TestCaseName: stdx.contract — @contractAssert：单表达式违反抛出
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.1：断言在标注位置求值，false 时抛 ContractCheckAssertException
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 函数体内标注 @contractAssert(y > 0)
 * @Brief: 2. 以 y=-1 调用
 * @Expect: ContractCheckAssertException
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var probeCount: Int64 = 0

func probe(b: Bool): Bool {
    probeCount += 1
    b
}

@Contract
func asrtSingle(y: Int64): Unit {
    @contractAssert(
        y > 0
    )
}


@Test
class TestTCC11 {
    @TestCase
    func run() {
        var caught = false
        try {
            asrtSingle(-1)
        } catch (e: ContractCheckAssertException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
