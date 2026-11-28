/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-25
 * @TestCaseName: stdx.contract — 函数契约：函数级辅助变量 × 声明初值
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.4：variable 声明处初值生效，契约可引用
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明 variable v: Int64 = 0 与 ensures r: r == v
 * @Brief: 2. 函数返回 0，验证 v 初值可见
 * @Expect: 通过，值正确
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable v: Int64 = 0
    ensures r: r == v
]
func fv(): Int64 {
    0
}

@Test
class TestFuncAuxInit {
    @TestCase
    func declaredInitValueVisible() {
        @Expect(fv(), 0)
    }
}
