/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-16
 * @TestCaseName: stdx.contract — 可见名称：实例成员契约引用 static 辅助变量（合法）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.1：实例成员的契约可引用 static 辅助变量
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类级 static variable total = 0
 * @Brief: 2. 实例成员契约 ensures r: r == total 引用并调用
 * @Expect: 合法
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    static variable total: Int64 = 0
]
public class InstanceContractStaticAux {
    public init() {}

    @Contract[
        ensures r: r == total
    ]
    public func get(): Int64 {
        0
    }
}

@Test
class TestInstContractStatic {
    @TestCase
    func instanceContractReadsStaticAux() {
        let c = InstanceContractStaticAux()
        @Expect(c.get(), 0)
    }
}
