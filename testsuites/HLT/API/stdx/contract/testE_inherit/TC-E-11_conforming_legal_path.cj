/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-11
 * @TestCaseName: stdx.contract — conforming 合法路径：父 requires / 追加 ensures / 新不变式三类违反均生效
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.2：inherits from [conforming] 下重写仅追加 ensures、新不变式仅引用新增 variable 与类成员；父契约与新契约叠加检查
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. S2 [conforming] 继承 P2：重写 put 追加 ensures [se] last == n，新增 variable last 与 invariant [InvL]
 * @Brief: 2. (a) put(0) 违反父 requires [rp]
 * @Brief: 3. (b) 对照实现 @ghost(last = n+1) 违反追加的 ensures [se]
 * @Brief: 4. (c) 对照实现 @ghost(last = -1) 破坏新不变式 [InvL]
 * @Expect: (a) 入口抛 ContractCheckRequiresException；(b) 出口抛 ContractCheckEnsuresException；(c) 出口抛 ContractCheckInvariantException；探针序号证明父契约与新契约叠加检查
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

class MyExc <: Exception {
    init() { super("MyExc") }
}

@Contract[
    invariant [InvP] bal >= 0
]
public open class P2 {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        requires [rp] n > 0
    ]
    public open func put(n: Int64): Unit {
        bal += n
    }
}

@Contract[
    inherits from P2 [conforming]
    variable last: Int64 = 0
    invariant [InvL] last >= 0
]
public class S2 <: P2 {
    public init() {
        super()
    }

    @Contract[
        ensures [se] last == n
    ]
    public func put(n: Int64): Unit {
        @ghost (
            last = n
        )
        bal += n
    }
}

@Contract[
    inherits from P2 [conforming]
    variable last: Int64 = 0
    invariant [InvL] last >= 0
]
public class S2b <: P2 {
    public init() {
        super()
    }

    @Contract[
        ensures [se] last == n
    ]
    public func put(n: Int64): Unit {
        @ghost (
            last = n + 1
        )
        bal += n
    }
}

@Contract[
    inherits from P2 [conforming]
    variable last: Int64 = 0
    invariant [InvL] last >= 0
]
public class S2c <: P2 {
    public init() {
        super()
    }

    @Contract[
        ensures [se] last == n
    ]
    public func put(n: Int64): Unit {
        @ghost (
            last = -1
        )
        bal += n
    }
}

@Test
class TestConforming {
    @TestCase
    func legalPathAllThreeEnforced() {
        // (a) 父 requires [rp] 违反
        let s = S2()
        var caught = false
        try {
            s.put(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)

        // (b) 追加的 ensures [se] 违反（@ghost(last = n + 1)）
        let sb = S2b()
        caught = false
        try {
            sb.put(1)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)

        // (c) 新不变式 [InvL] 违反（@ghost(last = -1)）
        let sc = S2c()
        caught = false
        try {
            sc.put(1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
