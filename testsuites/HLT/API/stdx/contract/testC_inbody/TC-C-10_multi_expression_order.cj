/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-C-10
 * @TestCaseName: stdx.contract — 循环不变式多表达式：按出现顺序检查，次条违反时首条已求值
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.2：多条不变式按代码出现顺序检查，任一为 false 即抛出
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 契约 @loopInvariant [ i >= 0（换行）i <= a.size ]
 * @Brief: 2. 进入前将 i 置为 a.size+1（首条真、次条假），零次迭代退出检查
 * @Expect: 首条已求值 1 次后，次条抛出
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

func sumMulti(a: Array<Int64>): Int64 {
    var s: Int64 = 0
    var i: Int64 = 4
    @loopInvariant[
        probe(i >= 0)
        i <= a.size
    ]
    (while (i < a.size) {
        s += a[i]
        i += 1
    })
    s
}

@Test
class TestMultiExprOrder {
    @TestCase
    func secondExpressionThrowsAfterFirstEvaluated() {
        let a: Array<Int64> = [1, 2, 3]
        probeCount = 0
        var caught = false
        try {
            sumMulti(a)
        } catch (e: ContractCheckLoopInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 1)
    }
}
