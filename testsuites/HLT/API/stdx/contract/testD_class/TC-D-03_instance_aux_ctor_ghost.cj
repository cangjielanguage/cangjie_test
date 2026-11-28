/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-03
 * @TestCaseName: stdx.contract — 类级辅助变量生命周期：类级实例 × 构造函数 @ghost
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.1：无初值的实例辅助变量可在主构造函数 @ghost 块中初始化
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明无初值 variable count
 * @Brief: 2. 主构造内 @ghost (count = 0)，成员契约引用
 * @Expect: 通过
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable count: Int64
]
public class InstAuxGhost {
    public init() {
        @ghost (
            count = 0
        )
    }

    @Contract[
        ensures r: r == count
    ]
    public func get(): Int64 {
        0
    }
}

@Test
class TestInstAuxGhost {
    @TestCase
    func ctorGhostInitializes() {
        let c = InstAuxGhost()
        @Expect(c.get(), 0)
    }
}
