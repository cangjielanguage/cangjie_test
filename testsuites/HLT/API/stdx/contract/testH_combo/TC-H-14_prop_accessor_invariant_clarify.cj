/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-14
 * @TestCaseName: stdx.contract — prop 访问器 × 类不变式：写入违反 set 契约确定抛 Requires；访问器是否检查不变式为澄清项
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.4 组合：prop 访问器契约与普通函数一致（set requires 确定生效）；访问器是否纳入所在类型的不变式检查规格未明确
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. Box 声明 invariant [InvV] v >= 0 与 mut prop value（get ensures [g] r >= 0 / set requires [s] n >= 0）
 * @Brief: 2. 对照 (c)：不变式成立时写 box.value = -1 → 确定抛 Requires
 * @Brief: 3. (a)(b)：字段直改 v=-1 后读/写 box.value → 记录是否抛 Invariant（澄清项）
 * @Expect: (c) → ContractCheckRequiresException（确定）。(a)(b) 澄清项：§3.3.4 只规定访问器契约"含义与普通函数一致"，未明确访问器是否检查不变式；记录是否抛 ContractCheckInvariantException 及 InvV 探针在入口/出口是否求值，确认后固化
 * @Note: 规格澄清项：§3.3.4 只规定访问器契约含义与普通函数一致，未明确访问器是否检查所在类型不变式。(a)(b) 记录实际行为，澄清后固化
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var probeVCount: Int64 = 0

func probeV(b: Bool): Bool {
    probeVCount += 1
    b
}

@Contract[
    invariant [InvV] probeV(v >= 0)
]
public class Box {
    public var v: Int64 = 0
    public init() {}

    @Contract[
        get ensures [g] r: r >= 0
        set requires [s] n >= 0
    ]
    public mut prop value: Int64 {
        get() {
            v
        }
        set(n) {
            v = n
        }
    }
}

@Test
class TestAccessorInvariant {
    @TestCase
    func setRequiresDeterministic_accessorsRecorded() {
        // (c) 不变式成立时写入 -1：set requires [s] 确定违反
        let fresh = Box()
        var caught = false
        try {
            fresh.value = -1
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)

        // (a) 不变式违反后读取（澄清项：访问器是否检查所在类型不变式规格未明确）。
        // 允许空间 = {入口抛 ContractCheckInvariantException（若检查不变式）,
        //             出口抛 ContractCheckEnsuresException（访问器自身契约 §3.3.4 确定生效）}
        // 静默返回 -1 不在允许空间内（getter ensures [g] r >= 0 必然违反）
        let broken = Box()
        broken.v = -1
        probeVCount = 0
        var readInv = false
        var readEnsures = false
        try {
            let r = broken.value
            let silentlyReturned = true
            @Expect(silentlyReturned, false)
        } catch (e: ContractCheckInvariantException) {
            readInv = true
        } catch (e: ContractCheckEnsuresException) {
            readEnsures = true
        }
        let readWithinAllowed = (readInv && probeVCount == 1) || (readEnsures && probeVCount == 0)
        @Expect(readWithinAllowed, true)
        // 实测记录（供澄清，非断言）：当前实现读取被不变式拦截，InvV 入口求值 1 次

        // (b) 不变式违反后写入 5（满足 set requires [s] n >= 0，澄清项同上）。
        // 允许空间 = {入口抛 ContractCheckInvariantException（若检查不变式）, 写入成功（v == 5）}
        broken.v = -1
        var writeInv = false
        try {
            broken.value = 5
        } catch (e: ContractCheckInvariantException) {
            writeInv = true
        }
        let writeWithinAllowed = writeInv || broken.v == 5
        @Expect(writeWithinAllowed, true)
        // 实测记录（供澄清，非断言）：当前实现写入被不变式拦截
    }
}
