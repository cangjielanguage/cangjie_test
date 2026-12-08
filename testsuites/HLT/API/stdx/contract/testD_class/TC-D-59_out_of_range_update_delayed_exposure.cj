/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-59
 * @TestCaseName: stdx.contract — @ghost × 不变式组合：检查范围外的 @ghost 更新延迟暴露：protBad() 不抛，随后 push 入口拦截
 * @TestCaseType: 功能测试
 * @Design Description: 验证 –：@ghost 更新落在哪两个检查点之间决定各检查点读到的值（样例：variable size/static total + 探针不变式 + Queue 方法族）
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. Queue 声明实例/static 辅助变量与探针不变式，方法族 push/badPush/badTotal/badStatic/badPushThrow/pushAbort
 * @Brief: 2. 检查范围外的 @ghost 更新延迟暴露：protBad() 不抛，随后 push 入口拦截
 * @Expect: protBad() 不抛异常（基线 TC-D-24：protected 成员不在 on_public 检查范围）；push(1) 入口抛 ContractCheckInvariantException，方法体未执行；入口按先静后实检查（static 读 total、实例读 size），实例不变式读值为 -1
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var probeCount: Int64 = 0
var probeReads: Array<Int64> = Array<Int64>(16, {_: Int64 => 0})

func probeV(x: Int64): Int64 {
    if (probeCount < 16) {
        probeReads[probeCount] = x
    }
    probeCount += 1
    x
}

var bodyEnd: Int64 = 0

@Contract[
    variable size: Int64 = 0
    static variable total: Int64 = 0
    on_public invariant [I] probeV(size) >= 0
    static invariant [SI] probeV(total) >= 0
]
public class Q59 {
    public init() {}

    protected func protBad(): Unit {
        @ghost (
            size = -1
        )
        bodyEnd += 1
    }

    public func push(n: Int64): Unit {
        @ghost (
            size = size + 1
            total = total + 1
        )
        bodyEnd += 1
    }

    public func badPush(): Unit {
        @ghost (
            size = -1
        )
        bodyEnd += 1
    }

    public func badTotal(): Unit {
        @ghost (
            total = -1
        )
        bodyEnd += 1
    }

    public static func badStatic(): Unit {
        @ghost (
            total = -1
        )
    }

    public func badPushThrow(): Unit {
        @ghost (
            size = -1
        )
        bodyEnd += 1
        throw UserExc()
    }

    public func pushAbort(): Unit {
        bodyEnd += 1
        throw UserExc()
    }
}

class UserExc <: Exception {
    init() { super("UserExc") }
}


@Test
class TestQ59 {
    @TestCase
    func run() {
        let q = Q59()
        bodyEnd = 0
        q.protBad()
        @Expect(bodyEnd, 1)

        probeCount = 0
        var caught = false
        try {
            q.push(1)
        } catch (e: ContractCheckInvariantException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(probeReads[1], -1)
        @Expect(probeCount, 2)
    }
}
