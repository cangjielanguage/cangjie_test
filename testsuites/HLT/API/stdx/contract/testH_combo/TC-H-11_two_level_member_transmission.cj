/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-11
 * @TestCaseName: stdx.contract — 继承叠加：成员契约两层传导（I.r 经 P 到 D）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4 组合：接口成员契约经中间类全继承再传到末端实现类，重写追加的 ensures 也随中间类传入
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 接口 I 的 foo 声明 requires [r] x > 0
 * @Brief: 2. P <: I（inherits from I）重写 foo 追加 ensures [e] r: r >= x，P.foo 返回 x-1
 * @Brief: 3. D <: P（inherits from P）不重写；以 D 实例调用 foo
 * @Brief: 4. x=0（违反 I.r）与 x=1（foo 返回 0，违反 e）
 * @Expect: x=0 → ContractCheckRequiresException（I.r 经 P 传到 D）；x=1 且 P.foo 返回 x-1 → ContractCheckEnsuresException（e 随 P 传入 D）。单层三组违反基线见 TC-E-01
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public interface ITrans {
    @Contract[
        requires [r] x > 0
    ]
    func foo(x: Int64): Int64
}

@Contract[
    inherits from ITrans
]
public open class PTrans <: ITrans {
    public init() {}

    @Contract[
        ensures [e] r: r >= x
    ]
    public func foo(x: Int64): Int64 {
        x - 1
    }
}

@Contract[
    inherits from PTrans
]
public class DTrans <: PTrans {
    public init() {
        super()
    }
}

@Test
class TestTwoLevelTransmission {
    @TestCase
    func contractsReachGrandchild() {
        let d = DTrans()
        var caught = false
        try {
            d.foo(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)

        caught = false
        try {
            d.foo(1)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
