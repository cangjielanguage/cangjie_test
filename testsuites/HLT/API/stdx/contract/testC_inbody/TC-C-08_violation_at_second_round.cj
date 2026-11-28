/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-C-08
 * @TestCaseName: stdx.contract — 循环不变式违反轮次：第 2 轮开始时违反
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.2：不变式在指定轮次违反时，异常在该轮检查点抛出
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. while 循环，a.size=3，不变式 i <= 1（第 2 轮 i=2 时违反）
 * @Brief: 2. 第 1 轮成立、第 2 轮违反
 * @Expect: 第 2 轮开始时抛出；探针记录第 1 轮 1 次成立求值
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var probeCount: Int64 = 0

var passCount: Int64 = 0

func probe(b: Bool): Bool {
    probeCount += 1
    if (b) {
        passCount += 1
    }
    b
}

func sumRound(a: Array<Int64>): Int64 {
    var s: Int64 = 0
    var i: Int64 = 0
    @loopInvariant[
        probe(i <= 1)
    ]
    (while (i < a.size) {
        s += a[i]
        i += 2
    })
    s
}

@Test
class TestSecondRound {
    @TestCase
    func violationAtRoundTwo() {
        let a: Array<Int64> = [1, 2, 3]
        probeCount = 0
        passCount = 0
        var caught = false
        try {
            sumRound(a)
        } catch (e: ContractCheckLoopInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 2)
        @Expect(passCount, 1)
    }
}
