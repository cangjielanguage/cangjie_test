/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-48
 * @TestCaseName: stdx.contract — 检查顺序：入口 requires 先于不变式；requires 违反不触发出口不变式检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证入口顺序：requires → 记录 throws → 不变式；异常出口顺序：不变式 → throws。requires 违反时不变式入口不求值，异常出口求值恰 1 次
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类不变式（含探针）+ 成员契约 requires amount > 0
 * @Brief: 2. bal=0 合法时以 amount=0 调用（仅 requires 违反）
 * @Expect: 入口抛 ContractCheckRequiresException，方法体未执行；入口不变式未求值（requires 先于不变式），出口不变式亦不求值——requires 违反抛出的契约异常不构成异常出口，不触发出口不变式检查（探针为 0）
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
    invariant [I] probe(bal >= 0)
]
public class OrderReq {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        requires amount > 0
    ]
    public func f(amount: Int64): Int64 {
        amount
    }
}

@Test
class TestOrderReq {
    @TestCase
    func requiresCheckedBeforeInvariant() {
        let acc = OrderReq()
        probeCount = 0
        var caught = false
        try {
            acc.f(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 0)
    }
}
