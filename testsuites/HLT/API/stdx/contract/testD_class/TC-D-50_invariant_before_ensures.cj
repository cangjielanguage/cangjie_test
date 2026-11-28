/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-50
 * @TestCaseName: stdx.contract — 检查顺序：正常出口不变式先于 ensures
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 正常出口顺序：不变式（先静后实）→ ensures
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类不变式 bal >= 0 + 成员契约 ensures（含探针）r: r > 0
 * @Brief: 2. breakInv() 且返回 -1：出口两者同时违反
 * @Expect: 先抛 ContractCheckInvariantException（不变式先于 ensures）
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
    invariant [I] bal >= 0
]
public class OrderEnsures {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        ensures r: probe(r > 0)
    ]
    public func breakInv(): Int64 {
        bal = -1
        -1
    }
}

@Test
class TestOrderEnsures {
    @TestCase
    func invariantCheckedBeforeEnsures() {
        let acc = OrderEnsures()
        probeCount = 0
        var caught = false
        try {
            acc.breakInv()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 0)
    }
}
