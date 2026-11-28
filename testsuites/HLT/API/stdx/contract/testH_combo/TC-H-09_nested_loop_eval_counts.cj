/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-09
 * @TestCaseName: stdx.contract — 循环栈：嵌套循环的检查次数与结构吻合
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.6.2 组合：外层 for 无退出检查、内层 while 每次进入轮首 3 + 退出 1、体内 assert 每轮 1 次
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 外层 for（n=2）@loopInvariant [j<=n]；内含 while（m=3）@loopInvariant [k<=m] + @contractAssert(total>=0)
 * @Brief: 2. 执行嵌套循环并核对探针计数
 * @Expect: 外层不变式 2 次（for 无退出检查）；内层每次进入求值 4 次（轮首 3 + 退出 1），共 8 次；assert 6 次；无异常
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var probeO: Int64 = 0
var probeI: Int64 = 0
var asrtCount: Int64 = 0

func stampO(b: Bool): Bool {
    probeO += 1
    b
}

func stampI(b: Bool): Bool {
    probeI += 1
    b
}

@Contract
func nestedLoop(): Unit {
    var total: Int64 = 0
    @loopInvariant[
        stampO(true)
    ]
    (for (j in 0..2) {
        var k: Int64 = 0
        @loopInvariant[
            stampI(k <= 3)
        ]
        (while (k < 3) {
            @contractAssert(
                total >= 0
            )
            asrtCount += 1
            total += 1
            k += 1
        })
    })
}

@Test
class TestNestedLoops {
    @TestCase
    func evalCountsMatchStructure() {
        probeO = 0
        probeI = 0
        asrtCount = 0
        nestedLoop()
        @Expect(probeO, 2)
        @Expect(probeI, 8)
        @Expect(asrtCount, 6)
    }
}
