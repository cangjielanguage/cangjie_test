/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-10
 * @TestCaseName: stdx.contract — 契约块形态：空块 @Contract[] 与简写 @Contract 编译通过且无检查行为
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1：@Contract [] 可简写为 @Contract，两者等价且无检查行为
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 以空块 @Contract[] 标注函数 f1，以简写 @Contract 标注函数 f2
 * @Brief: 2. 分别调用，任何输入均不触发契约异常
 * @Expect: 编译通过，无检查行为
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[]
func emptyBlock(n: Int64): Int64 {
    n
}

@Contract
func abbreviatedBlock(n: Int64): Int64 {
    n
}

@Test
class TestEmptyBlock {
    @TestCase
    func emptyAndAbbreviatedHaveNoChecks() {
        @Expect(emptyBlock(-1), -1)
        @Expect(abbreviatedBlock(-1), -1)
    }
}
