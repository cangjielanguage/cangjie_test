/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-F-10
 * @TestCaseName: stdx.contract — 关键字二义：prop 名为 get 且出现在 get 契约块内
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.5：契约子句起始处的 get 按契约关键字解释（指向 getter），不与同名 prop 混淆
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类声明 mut prop get: Int64，其契约块内 get 子句为 getter 声明 ensures r >= 0
 * @Brief: 2. 字段直改 stored=-1 后读取，getter 的 ensures 违反
 * @Expect: 编译通过，块内 get 按契约关键字解释
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public class PropNamedGet {
    public var stored: Int64 = 0
    public init() {}

    @Contract[
        get ensures r: r >= 0
    ]
    public mut prop get: Int64 {
        get() {
            stored
        }
        set(v) {
            stored = v
        }
    }
}

@Test
class TestGetBoundary {
    @TestCase
    func getKeywordInAccessorBlock() {
        var host = PropNamedGet()
        host.stored = -1
        var caught = false
        try {
            let v = host.get
            @Expect(v, -1)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
