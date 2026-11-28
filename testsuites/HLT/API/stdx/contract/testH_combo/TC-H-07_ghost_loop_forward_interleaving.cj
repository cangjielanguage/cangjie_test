/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-07
 * @TestCaseName: stdx.contract — 循环栈：@ghost 与 @loopInvariant 正向交织
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6 组合：每轮 轮首不变式→体→@ghost，末轮 @ghost 后仍有退出检查；checks == 2*i 每轮成立
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. ghostLoop 契约：variable checks = 0 + @loopInvariant [checks == 2*i]（含探针）
 * @Brief: 2. 体内先 i += 1 再 @ghost (checks += 2)，ghostLoop(3)
 * @Expect: 每轮轮首及退出检查 checks == 2*i 均成立；探针序号为"轮首不变式→体→@ghost"，退出检查在末轮 @ghost 之后
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var probeCount: Int64 = 0

func probe(b: Bool): Bool {
    probeCount += 1
    b
}

var seqIdx: Int64 = 0
var seqLog: Array<Int64> = Array<Int64>(16, {_: Int64 => 0})

func mark(c: Int64): Unit {
    if (seqIdx < 16) {
        seqLog[seqIdx] = c
    }
    seqIdx += 1
}

func probeLI(b: Bool): Bool {
    mark(1)
    b
}

func stamp(): Unit {
    mark(2)
}

@Contract[
    variable checks: Int64 = 0
]
func ghostLoop(n: Int64): Int64 {
    var i: Int64 = 0
    @loopInvariant[
        probeLI(checks == 2 * i)
    ]
    (while (i < n) {
        i += 1
        stamp()
        @ghost(
            checks = checks + 2
        )
    })
    i
}

@Test
class TestGhostLoopForward {
    @TestCase
    func forwardInterleavingHolds() {
        probeCount = 0
        seqIdx = 0
        @Expect(ghostLoop(3), 3)
        @Expect(seqIdx, 7)
        @Expect(seqLog[0], 1)
        @Expect(seqLog[1], 2)
        @Expect(seqLog[2], 1)
        @Expect(seqLog[3], 2)
        @Expect(seqLog[4], 1)
        @Expect(seqLog[5], 2)
        @Expect(seqLog[6], 1)
    }
}
