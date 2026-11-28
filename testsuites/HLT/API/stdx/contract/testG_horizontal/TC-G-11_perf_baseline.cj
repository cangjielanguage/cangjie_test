/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-11
 * @TestCaseName: stdx.contract — 性能：契约开启的制品跑基准记录开销基线
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §2/§3.2.8：契约检查开启带来时间开销，开销可度量并记录基线；本用例锁定功能正确性，计时数据由 CI 性能管道归档
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 带契约函数（含递归深栈场景）循环执行 N 次
 * @Brief: 2. 校验结果正确性，总耗时输出供基线记录
 * @Expect: 开启开销可度量并记录基线
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*
import std.time.*

@Contract[
    requires n >= 0
    ensures r: r >= 0
]
func deepSum(n: Int64): Int64 {
    if (n == 0) {
        return 0
    }
    deepSum(n - 1) + 1
}

@Test
class TestPerfBaseline {
    @TestCase
    func contractedLoopRunsCorrect() {
        var acc: Int64 = 0
        let start = DateTime.now()
        for (i in 0..1000) {
            acc += deepSum(10)
        }
        let elapsed = DateTime.now() - start
        @Expect(acc, 10000)
        println("contract-on baseline elapsed: ${elapsed}")
    }
}
