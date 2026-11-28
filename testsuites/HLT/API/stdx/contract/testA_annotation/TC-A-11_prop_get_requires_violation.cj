/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-11
 * @TestCaseName: stdx.contract — prop 语义代表：get requires 读取时违反抛 Requires 异常
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.4 + §3.2.1：prop get 契约中的 requires 在读取时按普通函数规则检查
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. mut prop 的 get 契约声明 requires stored > 0
 * @Brief: 2. 字段直改 stored = 0 后读取，条件违反
 * @Expect: ContractCheckRequiresException
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public class PropGetHost {
    public var stored: Int64 = 1
    public init() {}

    @Contract[
        get requires stored > 0
    ]
    public mut prop value: Int64 {
        get() {
            stored
        }
        set(v) {
            stored = v
        }
    }
}

@Test
class TestPropGetRequires {
    @TestCase
    func getRequiresEnforced() {
        var host = PropGetHost()
        host.stored = 0
        var caught = false
        try {
            let v = host.value
            @Expect(v, 0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
