/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-04
 * @TestCaseName: stdx.contract — 类级辅助变量生命周期：类级 static × static init @ghost
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.1：无初值的 static 辅助变量可在 static init 的 @ghost 块中初始化
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明无初值 static variable total
 * @Brief: 2. static init 内 @ghost (total = 0)，成员契约引用
 * @Expect: 通过
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    static variable total: Int64
]
public class StaticAuxGhost {
    static init() {
        @ghost (
            total = 0
        )
    }

    public init() {}

    @Contract[
        ensures r: r == total
    ]
    public func get(): Int64 {
        0
    }
}

@Test
class TestStaticAuxGhost {
    @TestCase
    func staticInitGhostInitializes() {
        let c = StaticAuxGhost()
        @Expect(c.get(), 0)
    }
}
