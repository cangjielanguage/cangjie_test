/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-01
 * @TestCaseName: stdx.contract — 标注位置：class 前类级契约（variable + invariant）编译通过且检查生效
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1/§3.1.2：class 定义前的 @Contract 块（类级 variable + invariant）编译通过，检查生效
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 在 class 前声明类级契约：variable count: Int64 = 0 与 invariant [I1] v >= 0
 * @Brief: 2. 正常实例化后调用成员方法，验证契约存在（不变式成立时通过）
 * @Brief: 3. 字段直改 v = -1 构造不变式违反后再调用，入口应拦截
 * @Expect: 编译通过，检查生效
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable count: Int64 = 0
    invariant [I1] v >= 0
]
public class AnnoClass {
    public var v: Int64 = 0
    public init() {}

    public func get(): Int64 {
        v
    }
}

@Test
class TestClassAnno {
    @TestCase
    func classAnnotationHoldsAndEnforces() {
        let c = AnnoClass()
        @Expect(c.get(), 0)

        var broken = AnnoClass()
        broken.v = -1
        var caught = false
        try {
            broken.get()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
