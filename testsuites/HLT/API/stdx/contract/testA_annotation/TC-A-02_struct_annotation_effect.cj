/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-02
 * @TestCaseName: stdx.contract — 标注位置：struct 前同类契约编译通过且检查生效
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.2：struct 定义前的 @Contract 块编译通过，检查生效
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 在 struct 前声明 variable count 与 invariant [I1] v >= 0
 * @Brief: 2. 正常调用通过；字段直改 v = -1 后调用，入口应拦截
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
public struct AnnoStruct {
    public var v: Int64 = 0
    public init() {}

    public func get(): Int64 {
        v
    }
}

@Test
class TestStructAnno {
    @TestCase
    func structAnnotationEnforces() {
        let s = AnnoStruct()
        @Expect(s.get(), 0)

        var broken = AnnoStruct()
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
