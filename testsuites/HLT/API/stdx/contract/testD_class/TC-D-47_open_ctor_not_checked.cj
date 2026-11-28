/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-47
 * @TestCaseName: stdx.contract — 不变式检查点矩阵：构造函数 — open 构造不检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：非 open 类构造出口检查不变式（先静后实）；open 类构造不检查
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. open 类构造内置 bal=-1，构造不检查，构造成功
 * @Expect: 不检查，构造成功（§3.3.2）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    invariant [I] bal >= 0
]
public open class TC47 {
    public var bal: Int64 = 0
    public init(b: Int64) {
        bal = b
    }
}


@Test
class TestTC47 {
    @TestCase
    func run() {
        let obj = TC47(-1)
        @Expect(obj.bal, -1)
    }
}
