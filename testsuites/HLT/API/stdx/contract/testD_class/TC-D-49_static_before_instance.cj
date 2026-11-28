/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-49
 * @TestCaseName: stdx.contract — 检查顺序：入口不变式先 static 后实例
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：入口检查不变式时先 static 后实例（以探针序号断言）
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类声明 static invariant（探针 S）与实例 invariant（探针 I）
 * @Brief: 2. 两者同时违反后调用成员函数，记录两个探针的全局序号
 * @Expect: ContractCheckInvariantException；探针求值序号证明 static 先于实例
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var seq: Int64 = 0
var seqS: Int64 = 0
var seqI: Int64 = 0

func probeS(b: Bool): Bool {
    seq += 1
    seqS = seq
    b
}

func probeI(b: Bool): Bool {
    seq += 1
    seqI = seq
    b
}

@Contract[
    static invariant [SI] probeS(cap >= 0)
    invariant [I] probeI(bal >= 0)
]
public class OrderStatic {
    public var bal: Int64 = 0
    public static var cap: Int64 = 100
    public init() {}

    public func get(): Int64 {
        0
    }
}

@Test
class TestOrderStatic {
    @TestCase
    func staticInvariantEvaluatedFirst() {
        let acc = OrderStatic()
        acc.bal = -1
        OrderStatic.cap = -1
        seq = 0
        var caught = false
        try {
            acc.get()
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(seqS < seqI, true)
        OrderStatic.cap = 100
    }
}
