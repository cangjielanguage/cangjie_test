/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-14
 * @TestCaseName: stdx.contract — 菱形全继承：检查顺序 A→B→C→D，共同祖先 A 恰 1 次
 * @TestCaseType: 功能测试
 * @Design Description: 验证：inherits from 按源码顺序先父后子；菱形共同祖先的契约只检查一次（以探针序号断言）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 菱形：A 声明 [IA]，B/C 各 inherits from A 并声明 [IB]/[IC]，D inherits from B, C 并声明 [ID]
 * @Brief: 2. D().touch() 触发全部检查，记录四个探针的全局序号
 * @Expect: 检查顺序 A→B→C→D（入口与出口各按序检查）；A 的探针在每个检查点恰求值 1 次，单次调用共 2 次（入口 1 次 + 出口 1 次，去重）)
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var seq: Int64 = 0
var cntIA: Int64 = 0
var seqIA: Int64 = 0
var seqIB: Int64 = 0
var seqIC: Int64 = 0
var seqID: Int64 = 0

func probeIA(): Bool {
    seq += 1
    cntIA += 1
    seqIA = seq
    true
}

func probeIB(): Bool {
    seq += 1
    seqIB = seq
    true
}

func probeIC(): Bool {
    seq += 1
    seqIC = seq
    true
}

func probeID(): Bool {
    seq += 1
    seqID = seq
    true
}

@Contract[
    invariant [IA] probeIA()
]
interface A {
    func touch(): Unit
}

@Contract[
    inherits from A
    invariant [IB] probeIB()
]
interface B <: A {
}

@Contract[
    inherits from A
    invariant [IC] probeIC()
]
interface C <: A {
}

@Contract[
    inherits from B
    inherits from C
    invariant [ID] probeID()
]
public class D <: B & C {
    public func touch(): Unit {}
}

@Test
class TestDiamond {
    @TestCase
    func orderABCD_and_A_once() {
        seq = 0
        cntIA = 0
        D().touch()
        @Expect(cntIA, 2)
        @Expect(seqIA < seqIB, true)
        @Expect(seqIB < seqIC, true)
        @Expect(seqIC < seqID, true)
    }
}
