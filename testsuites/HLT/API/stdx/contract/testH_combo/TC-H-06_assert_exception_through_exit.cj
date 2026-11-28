/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-06
 * @TestCaseName: stdx.contract — 循环栈：第 2 轮 assert 违反，契约异常经异常出口传播
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6/§3.3.2 组合：体内 assert 违反抛出的契约异常作为异常退出，异常出口不变式求值 1 次（通过）后异常传出，后续轮与 ensures 不求值
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. loopAssert 契约：ensures [E5] r >= 0；体内 @loopInvariant [i>=0 && i<=n] + @contractAssert (i < 1)
 * @Brief: 2. loopAssert(3)：第 2 轮 assert 违反
 * @Expect: 第 1 轮：轮首不变式→assert→体；第 2 轮：轮首不变式通过后 assert 抛 ContractCheckAssertException；后续轮、退出检查、E5 均不求值；该契约异常经异常出口，InvS→InvI 各求值 1 次（通过）后异常传出
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

open class MyExc <: Exception {
    init() { super("MyExc") }
}
class SubExc <: MyExc {
    init() { super() }
}
class OtherExc <: Exception {
    init() { super("OtherExc") }
}
class UserExc <: Exception {
    init() { super("UserExc") }
}
const LIMIT: Int64 = 100

var probeCount: Int64 = 0
var probeSCount: Int64 = 0
var probeLICount: Int64 = 0
var probeE5Count: Int64 = 0

func probe(b: Bool): Bool {
    probeCount += 1
    b
}

func probeS(b: Bool): Bool {
    probeSCount += 1
    b
}

func probeLI(b: Bool): Bool {
    probeLICount += 1
    b
}

func probeE5(b: Bool): Bool {
    probeE5Count += 1
    b
}

@Contract[
    static invariant [InvS] probeS(balS >= 0)
    invariant [InvI] probe(bal >= 0)
]
public class LoopAssertHost {
    public static var balS: Int64 = 0
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        ensures [E5] r: probeE5(r >= 0)
    ]
    public func loopAssert(n: Int64): Int64 {
        var i: Int64 = 0
        @loopInvariant[
            probeLI(i >= 0 && i <= n)
        ]
        (while (i < n) {
            @contractAssert(i < 1)
            i += 1
        })
        i
    }
}

@Test
class TestAssertThroughExit {
    @TestCase
    func assertExceptionPassesExitInvariantOnce() {
        let host = LoopAssertHost()
        probeCount = 0
        probeSCount = 0
        probeLICount = 0
        probeE5Count = 0
        var caught = false
        try {
            host.loopAssert(3)
        } catch (e: ContractCheckAssertException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 2)
        @Expect(probeSCount, 2)
        @Expect(probeLICount, 2)
        @Expect(probeE5Count, 0)
    }
}
