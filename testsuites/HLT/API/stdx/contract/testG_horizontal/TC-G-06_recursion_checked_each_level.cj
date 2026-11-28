/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-06
 * @TestCaseName: stdx.contract — 递归：直接递归每层入口检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.8：递归调用带契约的函数时每一层调用都检查该函数的契约（探针计数 = 递归深度）
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 函数 requires（含探针）arg >= 0，体内 if (arg > 0) 自调用 arg-1
 * @Brief: 2. 以 arg=3 调用（4 层递归）
 * @Expect: 每层入口检查（探针计数=递归深度）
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
    requires probe(arg >= 0)
]
func recurse(arg: Int64): Unit {
    if (arg > 0) {
        recurse(arg - 1)
    }
}

@Test
class TestRecursionLevels {
    @TestCase
    func eachLevelChecked() {
        probeCount = 0
        recurse(3)
        @Expect(probeCount, 4)
    }
}
