/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-10
 * @TestCaseName: stdx.contract — 异常可用性：7 类契约异常可捕获、可按类型区分，不导致程序终止
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.8：7 类 ContractCheck* 异常可被用户代码捕获并按类型区分；契约失败不触发比异常更严重的错误
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 分别构造 7 类契约各一条违反场景
 * @Brief: 2. 逐一捕获并断言异常类型互异
 * @Expect: 可捕获、可区分（§3.1.8），契约失败不导致程序终止
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable v: Int64
    invariant [I] bal >= 0
]
public class SevenHost {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        requires [r] n > 0
        ensures [e] r: r > 0
        throws [t] Exception if n > 100
    ]
    public func triple(n: Int64): Int64 {
        if (n < 0) {
            throw Exception("never")
        }
        if (n > 100) {
            1
        } else {
            -1
        }
    }

    @Contract[
        requires v >= 0
    ]
    public func ghostRead(): Int64 {
        0
    }

    public func breakInvariant(): Unit {
        bal = -1
    }
}

@Contract[
    requires n > 0
]
func loopHost(n: Int64): Int64 {
    var i: Int64 = 0
    @loopInvariant[
        i > n
    ]
    (while (i < n) {
        i += 1
    })
    i
}

@Contract
func assertHost(): Unit {
    @contractAssert(
        1 > 2
    )
}

@Test
class TestSevenExceptions {
    @TestCase
    func allSevenCatchableAndDistinct() {
        let host = SevenHost()

        var c1 = false
        try {
            host.triple(0)
        } catch (e: ContractCheckRequiresException) {
            c1 = true
        }
        @Expect(c1, true)

        var c2 = false
        try {
            host.triple(1)
        } catch (e: ContractCheckEnsuresException) {
            c2 = true
        }
        @Expect(c2, true)

        var c3 = false
        try {
            host.ghostRead()
        } catch (e: ContractCheckGhostStateException) {
            c3 = true
        }
        @Expect(c3, true)

        var c4 = false
        try {
            host.breakInvariant()
        } catch (e: ContractCheckInvariantException) {
            c4 = true
        }
        @Expect(c4, true)
        host.bal = 0

        var c5 = false
        try {
            loopHost(3)
        } catch (e: ContractCheckLoopInvariantException) {
            c5 = true
        }
        @Expect(c5, true)

        var c6 = false
        try {
            assertHost()
        } catch (e: ContractCheckAssertException) {
            c6 = true
        }
        @Expect(c6, true)

        var c7 = false
        try {
            host.triple(200)
        } catch (e: ContractCheckThrowsException) {
            c7 = true
        }
        @Expect(c7, true)
    }
}
