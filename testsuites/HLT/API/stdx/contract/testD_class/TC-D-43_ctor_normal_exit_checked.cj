/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-43
 * @TestCaseName: stdx.contract — 不变式检查点矩阵：构造函数 — 构造出口抛 Invariant
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：非 open 类构造出口检查不变式（先静后实）；open 类构造不检查
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 非 open 构造内置 bal=-1（Ctor43(-1)），构造出口抛 Invariant
 * @Expect: 构造出口抛 ContractCheckInvariantException
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    invariant [I] bal >= 0
]
public class TC43 {
    public var bal: Int64 = 0
    public init(b: Int64) {
        bal = b
    }
}


@Test
class TestTC43 {
    @TestCase
    func run() {
        var caught = false
        try {
            TC43(-1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
