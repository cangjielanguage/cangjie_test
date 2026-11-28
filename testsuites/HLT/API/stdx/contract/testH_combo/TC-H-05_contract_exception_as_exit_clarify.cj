/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-05
 * @TestCaseName: stdx.contract — 澄清项：契约检查抛出的异常作为异常出口，是否再经出口不变式核对
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2 未定义的交叉点：入口 requires 违反抛出的契约异常属于异常退出，出口是否再查不变式及最终传出哪个异常规格未定义
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. check 契约 requires [R3] n >= 0，类不变式 bal >= 0
 * @Brief: 2. acc.bal = -1 后 acc.check(-1)：入口 requires 与不变式同时违反
 * @Expect: 澄清项：入口 requires 先违反；抛出的 ContractCheckRequiresException 属异常退出，按 §3.3.2 出口应再查不变式（此时为假），最终传出 Requires 还是 Invariant 异常规格未定义。记录异常类型与不变式探针次数，确认后固化
 * @Note: 规格澄清项：契约异常作为异常出口的再核对行为规格未定义。本用例记录实际行为，澄清后固化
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

func probe(b: Bool): Bool {
    probeCount += 1
    b
}

@Contract[
    invariant [I] probe(bal >= 0)
]
public class CheckHost {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        requires [R3] n >= 0
    ]
    public func check(n: Int64): Int64 {
        n
    }
}

@Test
class TestContractExcExit {
    @TestCase
    func recordFinalExceptionType() {
        let acc = CheckHost()
        acc.bal = -1
        probeCount = 0
        var isRequires = false
        var isInvariant = false
        try {
            acc.check(-1)
        } catch (e: ContractCheckRequiresException) {
            isRequires = true
        } catch (e: ContractCheckInvariantException) {
            isInvariant = true
        }
        // 预期（§3.3.2）：requires 违反后经异常出口，不变式应再求值 1 次（同 TC-H-06 的
        // "契约异常经异常出口，不变式各求值 1 次" 规则）；入口 requires 先于不变式，入口不查
        @Expect(probeCount, 1)
        // 澄清项：最终传出 Requires 还是 Invariant 规格未定义，断言允许空间（二者取一）
        let contractExcPropagated = isRequires || isInvariant
        @Expect(contractExcPropagated, true)
    }
}
