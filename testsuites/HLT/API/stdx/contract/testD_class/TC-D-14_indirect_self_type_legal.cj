/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-14
 * @TestCaseName: stdx.contract — 辅助变量类型限制：间接引用所在类型（合法）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.1：辅助变量允许通过 Option 等间接引用所在类型
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. class Node 内声明 variable head: Option<Node2> = None
 * @Brief: 2. 成员契约 ensures r: r >= 0 引用后调用
 * @Expect: 合法（允许间接引用）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable head: Option<Node2> = None
]
public class Node2 {
    public init() {}

    @Contract[
        ensures r: r >= 0
    ]
    public func size(): Int64 {
        0
    }
}

@Test
class TestIndirectSelf {
    @TestCase
    func indirectReferenceLegal() {
        let n = Node2()
        @Expect(n.size(), 0)
    }
}
