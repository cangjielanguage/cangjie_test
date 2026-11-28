/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-01
 * @TestCaseName: stdx.contract — 单函数全栈：入口 R→R→T→InvS→InvI；每轮 轮首→assert→体→@ghost；出口 InvS→InvI→E1→E2
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2/§3.2.6 组合：requires 按声明序 → 记录 throws → 不变式（先静后实）；循环栈每轮 轮首不变式→assert→体→@ghost，while 退出再查；正常出口 不变式（先静后实）→ ensures（按声明序）
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. Acct 全栈样例：static/实例不变式 + 多条 requires/ensures/throws + 循环栈（@loopInvariant/@contractAssert/@ghost）+ 函数级辅助变量，全部子句埋探针
 * @Brief: 2. Acct().deposit(3)：全部通过，核对探针序列与循环不变式求值次数
 * @Expect: 全部通过；探针序号与上述顺序完全一致，每子句每检查点 1 次；循环不变式求值 4 次（轮首 3 + 退出 1）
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

var log: Array<Int64> = Array<Int64>(32, {_: Int64 => 0})
var logN: Int64 = 0

func stamp(code: Int64, b: Bool): Bool {
    if (logN < 32) {
        log[logN] = code
    }
    logN += 1
    b
}

@Contract[
    static variable sChecks: Int64 = 0
    static invariant [InvS] stamp(4, sChecks >= 0)
    invariant [InvI] stamp(5, bal >= 0)
]
public class Acct {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        requires [R1] stamp(1, amount > 0)
        requires [R2] stamp(2, amount <= 2 * LIMIT)
        ensures [E1] r: stamp(6, r == $pre(bal) + amount)
        ensures [E2] r: stamp(7, r >= 0)
        throws [T1] MyExc if stamp(3, amount > LIMIT)
        variable checks: Int64 = 0
    ]
    public func deposit(amount: Int64): Int64 {
        var i: Int64 = 0
        @loopInvariant[
            stamp(8, i >= 0 && i <= amount)
            checks == i
        ]
        (while (i < amount) {
            @contractAssert(stamp(9, bal >= 0))
            bal += 1
            i += 1
            @ghost(
                checks = checks + 1
                sChecks = sChecks + 1
            )
        })
        if (amount > LIMIT) {
            throw MyExc()
        }
        bal
    }
}

@Test
class TestFullStack {
    @TestCase
    func probeSequenceMatchesSpec() {
        logN = 0
        let acc = Acct()
        let r = acc.deposit(3)
        @Expect(r, 3)
        // 入口: 1,2,3,4,5；三轮 8,9 ×3；退出检查 8；出口 4,5,6,7
        @Expect(logN, 16)
        @Expect(log[0], 1)
        @Expect(log[1], 2)
        @Expect(log[2], 3)
        @Expect(log[3], 4)
        @Expect(log[4], 5)
        @Expect(log[5], 8)
        @Expect(log[6], 9)
        @Expect(log[7], 8)
        @Expect(log[8], 9)
        @Expect(log[9], 8)
        @Expect(log[10], 9)
        @Expect(log[11], 8)
        @Expect(log[12], 4)
        @Expect(log[13], 5)
        @Expect(log[14], 6)
        @Expect(log[15], 7)
    }
}
