/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-10
 * @TestCaseName: stdx.contract — 循环栈：退出检查先于出口检查点，循环后语句不执行
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.2/§3.3.2 组合：while 退出检查失败时先于出口不变式与 ensures，循环后的函数体尾部不执行
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. loopExit 契约：ensures [E6]（含探针）r >= 0；末轮体内将 i 置 n+1
 * @Brief: 2. 循环后语句修改全局 afterLoop，验证未执行
 * @Expect: 循环退出时 i(=4) <= 3 为假 → ContractCheckLoopInvariantException，先于出口不变式与 E6；bal = -1 未执行，异常出口 InvS→InvI 通过；E6 探针 0 次
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var afterLoop: Int64 = 0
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
public class LoopExitHost {
    public static var balS: Int64 = 0
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        ensures [E6] r: probe(r >= 0)
    ]
    public func loopExit(n: Int64): Int64 {
        var i: Int64 = 0
        @loopInvariant[
            i <= n
        ]
        (while (i < n) {
            i += 1
            if (i == n) {
                i = n + 1
            }
        })
        afterLoop = -1
        i
    }
}

@Test
class TestLoopExitOrder {
    @TestCase
    func exitCheckPrecedesBodyTail() {
        let host = LoopExitHost()
        afterLoop = 0
        probeCount = 0
        seqIdx = 0
        var caught = false
        try {
            host.loopExit(3)
        } catch (e: ContractCheckLoopInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(afterLoop, 0)
        @Expect(probeCount, 0)
        @Expect(seqIdx, 4)
        @Expect(seqLog[0], 1)
        @Expect(seqLog[1], 2)
        @Expect(seqLog[2], 1)
        @Expect(seqLog[3], 2)
    }
}
