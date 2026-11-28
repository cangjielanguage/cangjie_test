/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-31
 * @TestCaseName: stdx.contract — extend：块内成员契约合法且生效
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.5：extend 块内成员可声明函数级 variable 与 ensures，规则与普通成员相同
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. extend A 块内成员 f1：variable absX: Int64 = 0 + ensures [e] r: r >= 0
 * @Brief: 2. 调用使返回值违反 e
 * @Expect: 编译通过；调用使返回值违反 e → 抛 ContractCheckEnsuresException
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

public class ExtA31 {
    public init() {}
}

extend ExtA31 {
    @Contract[
        variable absX: Int64 = 0
        ensures [e] r: r >= 0
    ]
    public func f1(): Int64 {
        -1
    }
}

@Test
class TestExtendMember {
    @TestCase
    func extendMemberContractEnforced() {
        let a = ExtA31()
        var caught = false
        try {
            a.f1()
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
