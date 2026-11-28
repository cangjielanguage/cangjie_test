/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-19
 * @TestCaseName: stdx.contract — 函数契约：契约表达式引用全局变量
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.1：requires 位置可见名称包括全局变量
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明全局变量 LIMIT=10 与契约 requires LIMIT > 0
 * @Brief: 2. 直接调用，验证 LIMIT 值可见且正确
 * @Expect: 值可见且正确
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var LIMIT: Int64 = 10

@Contract[
    requires LIMIT > 0
]
func checkGlobal(): Int64 {
    LIMIT
}

@Test
class TestGlobalRef {
    @TestCase
    func globalVisibleInContract() {
        @Expect(checkGlobal(), 10)
        LIMIT = -1
        var caught = false
        try {
            checkGlobal()
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
        LIMIT = 10
    }
}
