/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-13
 * @TestCaseName: stdx.contract — 继承叠加：[conforming] × @ghost 时序（先于出口不变式执行）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.2/§3.3.3 组合：重写体内的 @ghost 先于出口不变式与追加的 ensures 执行，出口读到更新后的值
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 父类 P3 的 put 声明 requires amount > 0
 * @Brief: 2. 子类 [conforming] 新增 variable last + invariant [InvL] last >= 0，重写追加 ensures [le] last == amount，体内 @ghost (last = amount)
 * @Brief: 3. 正向：put(1) 通过；对照类把 @ghost 改为 last = 0 - amount
 * @Expect: 正向：出口 InvL 与 le 读到的 last 均为 amount，通过；对照：@ghost 先于出口不变式执行 → ContractCheckInvariantException。三类违反构造见 TC-E-11，不重复
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public open class P3 {
    public init() {}

    @Contract[
        requires amount > 0
    ]
    public open func put(amount: Int64): Unit {
        amount
    }
}

@Contract[
    inherits from P3 [conforming]
    variable last: Int64 = 0
    invariant [InvL] last >= 0
]
public class G13 <: P3 {
    public init() {
        super()
    }

    @Contract[
        ensures [le] last == amount
    ]
    public func put(amount: Int64): Unit {
        @ghost(
            last = amount
        )
    }
}

@Contract[
    inherits from P3 [conforming]
    variable last: Int64 = 0
    invariant [InvL] last >= 0
]
public class G13c <: P3 {
    public init() {
        super()
    }

    @Contract[
        ensures [le] last == amount
    ]
    public func put(amount: Int64): Unit {
        @ghost(
            last = 0 - amount
        )
    }
}

@Test
class TestConformingGhostTiming {
    @TestCase
    func ghostRunsBeforeExitChecks() {
        let ok = G13()
        ok.put(1)

        let bad = G13c()
        var caught = false
        try {
            bad.put(1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
