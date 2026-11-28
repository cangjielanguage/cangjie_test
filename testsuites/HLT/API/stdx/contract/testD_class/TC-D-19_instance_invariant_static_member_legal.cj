/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-19
 * @TestCaseName: stdx.contract — 可见名称：实例不变式引用 static 成员变量（合法）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：实例 invariant 可使用实例与静态成员
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类内声明 public static var cap = 100 与实例 invariant [I] cap >= 0
 * @Brief: 2. 正常调用通过；置 cap = -1 后调用，入口拦截
 * @Expect: 合法
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    invariant [I] cap >= 0
]
public class InstanceInvStaticMember {
    public static var cap: Int64 = 100
    public init() {}

    public func get(): Int64 {
        0
    }
}

@Test
class TestInstInvStaticMember {
    @TestCase
    func instanceInvariantReadsStaticMember() {
        let c = InstanceInvStaticMember()
        @Expect(c.get(), 0)

        InstanceInvStaticMember.cap = -1
        var caught = false
        try {
            c.get()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        InstanceInvStaticMember.cap = 100
    }
}
