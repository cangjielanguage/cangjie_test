/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-03
 * @TestCaseName: stdx.contract — 标注位置：interface 前不变式 + 成员契约，实现类经 inherits from 生效
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.2：interface 前标注不变式与成员契约编译通过；实现类以 inherits from 继承后检查生效
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. interface 声明 invariant [Inv] 与成员 requires [r1] n > 0
 * @Brief: 2. 实现类 Dw 以 inherits from 继承
 * @Brief: 3. 以违反 r1 的输入调用（n=0），入口应抛 Requires 异常
 * @Expect: 编译通过，检查生效
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    invariant [Inv] bal >= 0
]
interface IAnnoWallet {
    @Contract[
        requires [r1] n > 0
    ]
    func deposit(n: Int64): Int64
}

@Contract[
    inherits from IAnnoWallet
]
public class AnnoDw <: IAnnoWallet {
    public var bal: Int64 = 0
    public init() {}

    public func deposit(n: Int64): Int64 {
        bal += n
        bal
    }
}

@Test
class TestInterfaceAnno {
    @TestCase
    func interfaceAnnotationEnforces() {
        let w = AnnoDw()
        var caught = false
        try {
            w.deposit(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
