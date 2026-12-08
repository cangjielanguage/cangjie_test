/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-15
 * @TestCaseName: stdx.contract — 菱形混合：B 选择性继承 IA、C 全继承，IA 不重复检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证：全部继承与选择性继承并存时，共同祖先契约只检查一次（IA 经 B 后，经 C 不重复）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. A 声明 [IA][IA2]；B 改为 inherits invariant A.IA（选择性）；C 保持 inherits from A；D 双继承
 * @Brief: 2. D().touch() 记录探针序号
 * @Expect: 顺序：IA（经 B）→ IA2（经 C）→ ID；IA 在每个检查点不重复（单次调用共 2 次：入口 1 次 + 出口 1 次）)
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var seq: Int64 = 0
var cntIA: Int64 = 0
var seqIA: Int64 = 0
var seqIA2: Int64 = 0
var seqID: Int64 = 0

func probeIA(): Bool {
    seq += 1
    cntIA += 1
    seqIA = seq
    true
}

func probeIA2(): Bool {
    seq += 1
    seqIA2 = seq
    true
}

func probeID(): Bool {
    seq += 1
    seqID = seq
    true
}

@Contract[
    invariant [IA] probeIA()
    invariant [IA2] probeIA2()
]
interface A2 {
    func touch(): Unit
}

@Contract[
    inherits invariant A2.IA
]
interface B2 <: A2 {
}

@Contract[
    inherits from A2
]
interface C2 <: A2 {
}

@Contract[
    inherits from B2
    inherits from C2
    invariant [ID] probeID()
]
public class D2 <: B2 & C2 {
    public func touch(): Unit {}
}

@Test
class TestDiamondMixed {
    @TestCase
    func selectiveAndFullDoNotRepeatIA() {
        seq = 0
        cntIA = 0
        D2().touch()
        @Expect(cntIA, 2)
        @Expect(seqIA < seqIA2, true)
        @Expect(seqIA2 < seqID, true)
    }
}
