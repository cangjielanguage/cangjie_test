/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-12
 * @TestCaseName: stdx.contract — prop 语义代表：set ensures 写入后违反抛 Ensures 异常
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.4 + §3.2.2：prop set 契约中的 ensures 在写入完成后按普通函数规则检查
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. mut prop 的 set 契约声明 ensures stored >= 0
 * @Brief: 2. set 体内无条件写入，以负值写入使出口条件违反
 * @Expect: ContractCheckEnsuresException
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public class PropSetHost {
    public var stored: Int64 = 0
    public init() {}

    @Contract[
        set ensures stored >= 0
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
class TestPropSetEnsures {
    @TestCase
    func setEnsuresEnforced() {
        let host = PropSetHost()
        var caught = false
        try {
            host.value = -1
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
