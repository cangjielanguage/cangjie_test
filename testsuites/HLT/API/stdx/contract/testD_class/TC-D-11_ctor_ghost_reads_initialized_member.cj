/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-11
 * @TestCaseName: stdx.contract — 辅助变量引用物：构造 @ghost 块读取已初始化普通成员（合法）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.1：构造函数 @ghost 块可读取此前已初始化的普通成员
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 成员 v 声明初值 5，构造 @ghost (count = v)
 * @Brief: 2. 成员契约 ensures r: r == count 引用
 * @Expect: 合法
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable count: Int64
]
public class CtorGhostRead {
    public var v: Int64 = 5
    public init() {
        @ghost (
            count = v
        )
    }

    @Contract[
        ensures r: r == count
    ]
    public func get(): Int64 {
        5
    }
}

@Test
class TestCtorGhostRead {
    @TestCase
    func ctorGhostReadsMember() {
        let c = CtorGhostRead()
        @Expect(c.get(), 5)
    }
}
