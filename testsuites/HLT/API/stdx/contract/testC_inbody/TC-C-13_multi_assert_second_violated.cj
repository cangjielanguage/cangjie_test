/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-C-13
 * @TestCaseName: stdx.contract — @contractAssert：多表达式次条违反
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.1：多个断言按顺序求值，次条违反时首条已求值
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 双表达式 @contractAssert(y > 0 换行 z > 0)
 * @Brief: 2. 以 y=1、z=-1 调用，首条成立、次条违反
 * @Expect: 次条抛出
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
func asrtSecond(y: Int64, z: Int64): Unit {
    @contractAssert(
        probe(y > 0)
        z > 0
    )
}

@Test
class TestSecondAssert {
    @TestCase
    func secondExpressionThrows() {
        probeCount = 0
        var caught = false
        try {
            asrtSecond(1, -1)
        } catch (e: ContractCheckAssertException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 1)
    }
}
