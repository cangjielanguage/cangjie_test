/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-16
 * @TestCaseName: stdx.contract — 多父类型顺序：T1 契约先于 T2，当前类新声明最后
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.3：多个 inherits from 按源码顺序检查，当前类新声明的契约最后
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 互不相关接口 T1I/T2I 各声明具名不变式；MP 按源码顺序 inherits from T1I、T2I 并声明自身 [ID]
 * @Brief: 2. MP().touch() 记录探针序号
 * @Expect: T1 契约先于 T2，当前类新声明最后（探针序号断言）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var seq: Int64 = 0
var seqT1: Int64 = 0
var seqT2: Int64 = 0
var seqOwn: Int64 = 0

func probeT1(): Bool {
    seq += 1
    seqT1 = seq
    true
}

func probeT2(): Bool {
    seq += 1
    seqT2 = seq
    true
}

func probeOwn(): Bool {
    seq += 1
    seqOwn = seq
    true
}

@Contract[
    invariant [T1] probeT1()
]
interface T1I {
    func touch(): Unit
}

@Contract[
    invariant [T2] probeT2()
]
interface T2I {
    func touch(): Unit
}

@Contract[
    inherits from T1I
    inherits from T2I
    invariant [ID] probeOwn()
]
public class MP <: T1I & T2I {
    public func touch(): Unit {}
}

@Test
class TestMultiParentOrder {
    @TestCase
    func sourceOrderT1ThenT2ThenOwn() {
        seq = 0
        MP().touch()
        @Expect(seqT1 < seqT2, true)
        @Expect(seqT2 < seqOwn, true)
    }
}
