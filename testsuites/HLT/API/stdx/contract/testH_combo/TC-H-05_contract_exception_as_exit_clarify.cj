/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-05
 * @TestCaseName: stdx.contract — requires 违反经异常出口：传出 Requires 异常且不再触发出口不变式检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证：入口 requires 违反抛出的契约异常不构成异常出口，不再触发出口不变式检查，最终传出 ContractCheckRequiresException
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. check 契约 requires [R3] n >= 0，类不变式 bal >= 0
 * @Brief: 2. acc.bal = -1 后 acc.check(-1)：入口 requires 与不变式同时违反
 * @Expect: 入口抛 ContractCheckRequiresException，出口不变式不求值（探针 0 次）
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
        // 预期：requires 违反抛出的契约异常不构成异常出口，不触发出口不变式检查
        @Expect(probeCount, 0)
        @Expect(isRequires, true)
        @Expect(isInvariant, false)
    }
}
