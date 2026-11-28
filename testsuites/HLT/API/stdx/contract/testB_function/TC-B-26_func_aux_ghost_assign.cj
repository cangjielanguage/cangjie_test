/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-26
 * @TestCaseName: stdx.contract — 函数契约：函数级辅助变量 × @ghost 赋值
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.4/§3.2.6.3：@ghost 块在契约检查开启时执行，更新对契约可见
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明无初值 variable v，函数体 @ghost (v = 1) 后返回 1
 * @Brief: 2. ensures r: r == v 引用更新后的 v
 * @Expect: 通过
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable v: Int64
    ensures r: r == v
]
func fg(): Int64 {
    @ghost (
        v = 1
    )
    1
}

@Test
class TestFuncAuxGhost {
    @TestCase
    func ghostUpdateVisibleToEnsures() {
        @Expect(fg(), 1)
    }
}
