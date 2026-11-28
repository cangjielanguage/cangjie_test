/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-08
 * @TestCaseName: stdx.contract — 循环栈：@ghost 与 @loopInvariant 反向（轮首不变式先于体尾 @ghost）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6 组合：不变式在轮首、@ghost 在体尾，反向增量使第 2 轮轮首检查失败
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 同结构反向：@ghost (checks += 1)，不变式 checks == 2*i
 * @Brief: 2. ghostLoopRev(3)：第 2 轮轮首 checks(1) == 2*i(2) 为假
 * @Expect: 第 2 轮轮首 checks(=1) == 2*i(=2) 为假 → ContractCheckLoopInvariantException（不变式在轮首、@ghost 在体尾）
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
    variable checks: Int64 = 0
]
func ghostLoopRev(n: Int64): Int64 {
    var i: Int64 = 0
    @loopInvariant[
        probe(checks == 2 * i)
    ]
    (while (i < n) {
        i += 1
        @ghost(
            checks = checks + 1
        )
    })
    i
}

@Test
class TestGhostLoopReversed {
    @TestCase
    func reversedIncrementFailsAtRoundTwo() {
        probeCount = 0
        var caught = false
        try {
            ghostLoopRev(3)
        } catch (e: ContractCheckLoopInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 2)
    }
}
