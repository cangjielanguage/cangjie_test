/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-12
 * @TestCaseName: stdx.contract — 继承叠加：菱形异常出口按 A→B→C→D 检查，A 每检查点 1 次
 * @TestCaseType: 功能测试
 * @Design Description: 验证组合：异常出口的继承链不变式同样按先父后子、共同祖先去重执行
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 菱形 A/B/C/D 各声明探针不变式
 * @Brief: 2. D 的方法抛 UserExc，触发异常出口检查链
 * @Expect: 异常出口不变式按 A→B→C→D 检查，A 每个检查点恰 1 次（入口 1 次 + 异常出口 1 次，共 2 次）；UserExc 原样传播。去重基线见 TC-E-14
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

class MyExc <: Exception {
    init() { super("MyExc") }
}
class UserExc <: Exception {
    init() { super("UserExc") }
}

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
interface HA {
    func touch(): Unit
}

@Contract[
    inherits from HA
    invariant [IB] probeIB()
]
interface HB <: HA {
}

@Contract[
    inherits from HA
    invariant [IC] probeIC()
]
interface HC <: HA {
}

@Contract[
    inherits from HB
    inherits from HC
    invariant [ID] probeID()
]
public class HD <: HB & HC {
    public func touch(): Unit {
        throw UserExc()
    }
}

@Test
class TestDiamondExceptionExit {
    @TestCase
    func exceptionExitOrderABCD_A_once() {
        seq = 0
        cntIA = 0
        var caught = false
        try {
            HD().touch()
        } catch (e: UserExc) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(cntIA, 2)
        @Expect(seqIA < seqIB, true)
        @Expect(seqIB < seqIC, true)
        @Expect(seqIC < seqID, true)
    }
}
