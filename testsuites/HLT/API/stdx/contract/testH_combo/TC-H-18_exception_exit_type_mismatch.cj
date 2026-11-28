/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-18
 * @TestCaseName: stdx.contract — 异常出口：throws 条件真但抛出类型不符 → ContractCheckThrowsException
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2/§3.2.3 组合：异常出口不变式通过后核对 throws；条件真但抛出类型与声明不符时抛契约异常
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. withdrawWrong 契约：ensures [E3] r > 0 + throws [T2] MyExc if amount < 0
 * @Brief: 2. withdrawWrong(-1)：不变式成立、T2 真、抛 UserExc（类型不符），E3 本应违反
 * @Expect: 异常出口 InvS→InvI 通过 → 核对 throws → ContractCheckThrowsException；E3 探针 0 次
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
var seqIdx: Int64 = 0
var seqLog: Array<Int64> = Array<Int64>(16, {_: Int64 => 0})

func probe(b: Bool): Bool {
    probeCount += 1
    b
}

func mark(c: Int64): Unit {
    if (seqIdx < 16) {
        seqLog[seqIdx] = c
    }
    seqIdx += 1
}

func probeS(b: Bool): Bool {
    mark(1)
    b
}

func probeI(b: Bool): Bool {
    mark(2)
    b
}

@Contract[
    static invariant [InvS] probeS(balS >= 0)
    invariant [InvI] probeI(bal >= 0)
]
public class WrongExcHost {
    public static var balS: Int64 = 0
    public var bal: Int64 = 10
    public init() {}

    @Contract[
        ensures [E3] r: probe(r > 0)
        throws [T2] MyExc if amount < 0
    ]
    public func withdrawWrong(amount: Int64): Int64 {
        if (amount < 0) {
            throw UserExc()
        }
        bal
    }
}

@Test
class TestTypeMismatch {
    @TestCase
    func throwsCheckedAfterInvariants() {
        let host = WrongExcHost()
        probeCount = 0
        seqIdx = 0
        var caught = false
        try {
            host.withdrawWrong(-1)
        } catch (e: ContractCheckThrowsException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeCount, 0)
        @Expect(seqIdx, 4)
        @Expect(seqLog[0], 1)
        @Expect(seqLog[1], 2)
        @Expect(seqLog[2], 1)
        @Expect(seqLog[3], 2)
    }
}
