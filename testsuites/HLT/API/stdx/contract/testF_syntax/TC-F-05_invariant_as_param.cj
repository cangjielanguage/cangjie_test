/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-F-05
 * @TestCaseName: stdx.contract — 关键字二义：invariant 作参数名 + 括号消歧
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.5：invariant 是契约关键字，用户程序仍可用作变量名；契约表达式以括号消歧后按标识符解释
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明 @Contract [ requires (n > invariant) ] 与 func f(n: Int64, invariant: Int64)
 * @Brief: 2. 调用 f(2, 1)（0 > 1 为 false 前置条件成立）与 f(0, 1)（违反）
 * @Expect: 编译通过，调用 f(0, 1) 时 n > <关键字> 为 false → 入口抛 ContractCheckRequiresException，括号内关键字按变量名解释、检查语义正确
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    requires (n > invariant)
]
func f(n: Int64, invariant: Int64): Int64 {
    n
}

@Test
class TestKeywordInvariant {
    @TestCase
    func keywordAsParamDisambiguated() {
        @Expect(f(2, 1), 2)

        var caught = false
        try {
            f(0, 1)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
