/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-02
 * @TestCaseName: stdx.contract — 多条 ensures 同时违反：按声明顺序首条抛出
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.1 顺序规则在 ensures 上的应用：多条 ensures 同时违反时按声明顺序首条抛出，次条不求值
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. badReturn 契约：ensures [S1] r > 0 与 ensures [S2]（含探针）r < 0，恒返回 0
 * @Brief: 2. 调用 badReturn()，两子句同时违反
 * @Expect: 出口按声明顺序抛 S1 的 ContractCheckEnsuresException；S2 探针 0 次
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

@Contract[
    ensures [S1] r: r > 0
    ensures [S2] r: probe(r < 0)
]
func badReturn(): Int64 {
    0
}

@Test
class TestMultiEnsures {
    @TestCase
    func firstEnsuresThrowsInOrder() {
        probeCount = 0
        var caught = false
        try {
            badReturn()
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 0)
    }
}
