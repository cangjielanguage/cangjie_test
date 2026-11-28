/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-C-07
 * @TestCaseName: stdx.contract — 循环不变式检查时机：do-while 3 次 × 成立版
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.2：for 每轮开始、while 每轮开始及退出（0 次迭代仍查 1 次）、do-while 每轮体后条件前；for 0 轮不检查
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 被测循环携带不变式（成立版 + 探针（成立时恒为 true，探针计数求值次数））
 * @Brief: 2. 以 a.size=3 执行，观察异常出现时机/探针计数
 * @Expect: 通过；探针求值 3 次（每轮体后各 1 次）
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


func sum3(a: Array<Int64>): Int64 {
    var s: Int64 = 0
    var i: Int64 = 0
    @loopInvariant[
        probe(i >= 0 && i <= a.size)
    ]
    (do {
        s += a[i]
        i += 1
    } while (i < a.size))
    s
}


@Test
class TestTCC07 {
    @TestCase
    func run() {
        let a: Array<Int64> = [1, 2, 3]
        probeCount = 0
        @Expect(sum3(a), 6)
        @Expect(probeCount, 3)
    }
}
