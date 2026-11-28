/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-44
 * @TestCaseName: stdx.contract — 不变式检查点矩阵：构造函数 — 构造出口先静后实检查后抛 Invariant
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：非 open 类构造出口检查不变式（先静后实）；open 类构造不检查
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 静+实均违反（cap 置负且 Ctor44(-1)），构造出口先静后实检查后抛 Invariant
 * @Expect: 抛 ContractCheckInvariantException
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    invariant [I] bal >= 0
    static invariant [SI] cap >= 0
]
public class TC44 {
    public var bal: Int64 = 0
    public static var cap: Int64 = 100
    public init(b: Int64) {
        bal = b
    }
}


@Test
class TestTC44 {
    @TestCase
    func run() {
        TC44.cap = -1
        var caught = false
        try {
            TC44(-1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
