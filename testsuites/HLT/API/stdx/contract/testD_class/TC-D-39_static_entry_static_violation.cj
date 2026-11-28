/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-39
 * @TestCaseName: stdx.contract — 不变式检查点矩阵：static 成员函数 — 入口抛 Invariant
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：static 成员函数仅检查 static 不变式，不检查实例不变式；入口/正常出口/异常出口均检查
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 静态字段 cap 置负后调用 static 方法 plain()
 * @Brief: 2. 观察异常出现时机或不检查
 * @Expect: 抛 ContractCheckInvariantException
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    static invariant [SI] cap >= 0
]
public class SC39 {
    public static var cap: Int64 = 100
    public init() {}

    public static func plain(): Int64 {
        1
    }
}


@Test
class TestSC39 {
    @TestCase
    func run() {
        SC39.cap = -1
        var caught = false
        try {
            SC39.plain()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        SC39.cap = 100
    }
}
