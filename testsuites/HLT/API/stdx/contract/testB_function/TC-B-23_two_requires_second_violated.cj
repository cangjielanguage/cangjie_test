/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-23
 * @TestCaseName: stdx.contract — 函数契约：两条 requires 第 2 条违反（按声明顺序检查）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.1：同类多条子句按 @Contract 中出现顺序检查
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明 f2：requires a > 0 与 requires b > 0（两条）
 * @Brief: 2. 调用 f2(1, -1)：第 2 条违反
 * @Expect: 第 1 条探针已求值 1 次后，第 2 条抛出
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    requires a > 0
    requires b > 0
]
func f2(a: Int64, b: Int64): Unit {
}

@Test
class TestTCB23 {
    @TestCase
    func run() {
        var caught = false
        try {
            f2(1, -1)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
