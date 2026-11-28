/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-17
 * @TestCaseName: stdx.contract — 构造函数：各选择器的不变式均在构造出口检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 组合：on_private/on_public 选择器的检查位置均含构造函数，构造出口抛 Invariant；open 类对照不检查
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 非 open 类分别以 on_private invariant 与 on_public invariant 声明 bal >= 0，构造置 bal=-1
 * @Brief: 2. open 类对照：同样构造置 bal=-1
 * @Expect: 两种选择器均在构造出口抛 ContractCheckInvariantException（§3.3.2 各选择器的检查位置均含构造函数）；open 类对照不检查（TC-D-47）。默认选择器基线见 TC-D-43
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    on_private invariant [I] bal >= 0
]
public class SelPrivCtor {
    public var bal: Int64 = 0
    public init() {
        bal = -1
    }
}

@Contract[
    on_public invariant [I] bal >= 0
]
public class SelPubCtor {
    public var bal: Int64 = 0
    public init() {
        bal = -1
    }
}

@Contract[
    invariant [I] bal >= 0
]
public open class OpenCtor {
    public var bal: Int64 = 0
    public init() {
        bal = -1
    }
}

@Test
class TestSelectorCtor {
    @TestCase
    func bothSelectorsCheckCtorExit() {
        var caught = false
        try {
            SelPrivCtor()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)

        caught = false
        try {
            SelPubCtor()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)

        let ok = OpenCtor()
        @Expect(ok.bal, -1)
    }
}
