/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-20
 * @TestCaseName: stdx.contract — 函数契约：契约表达式引用类成员变量
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.1：成员函数契约可引用类成员变量
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类成员 var size，成员契约 requires this.size >= 0
 * @Brief: 2. size 置负后调用，条件违反
 * @Expect: 值可见且正确
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public class MemberScope {
    public var size: Int64 = 1
    public init() {}

    @Contract[
        requires size >= 0
    ]
    public func check(): Int64 {
        size
    }
}

@Test
class TestMemberRef {
    @TestCase
    func memberVisibleInContract() {
        let scope = MemberScope()
        @Expect(scope.check(), 1)
        scope.size = -1
        var caught = false
        try {
            scope.check()
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
