/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-08
 * @TestCaseName: stdx.contract — 限制行为：type 别名实现的类型不继承契约
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.6：type 定义的类型重命名不会还原成原类型，契约按源码类型名查找，经别名实现不继承契约
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明带成员契约的接口 AliasI 与别名 type AliasIQ = AliasI
 * @Brief: 2. 类 Buf 经别名实现（class Buf <: AliasIQ），以违反契约的输入调用
 * @Expect: 找不到契约：不继承、不报错
 * @Note: 规格场景另含 import as 别名（§3.6），需多包工程验证；单文件以 type 别名锁定同一条限制规则
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
interface AliasI {
    @Contract[
        requires [r1] n > 0
    ]
    func deposit(n: Int64): Int64
}

type AliasIQ = AliasI

public class Buf <: AliasIQ {
    public init() {}

    public func deposit(n: Int64): Int64 {
        n
    }
}

@Test
class TestTypeAlias {
    @TestCase
    func aliasDoesNotCarryContracts() {
        let b = Buf()
        @Expect(b.deposit(0), 0)
        @Expect(b.deposit(-1), -1)
    }
}
