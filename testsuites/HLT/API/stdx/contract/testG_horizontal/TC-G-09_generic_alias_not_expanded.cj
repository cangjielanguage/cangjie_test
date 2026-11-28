/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-09
 * @TestCaseName: stdx.contract — 限制行为：泛型别名不展开，契约不继承
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.6：type IntQueue = Queue<Int64> 的别名不会展开成 Queue<Int64>，经别名实现不继承契约
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明泛型接口 GQueue<T> 与别名 type GIntQueue = GQueue<Int64>
 * @Brief: 2. 类经别名实现，以违反契约的输入调用
 * @Expect: 同上，别名不展开
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
interface GQueue<T> {
    @Contract[
        requires [r1] n > 0
    ]
    func deposit(n: Int64): Int64
}

type GIntQueue = GQueue<Int64>

public class GBuf <: GIntQueue {
    public init() {}

    public func deposit(n: Int64): Int64 {
        n
    }
}

@Test
class TestGenericAlias {
    @TestCase
    func genericAliasNotExpanded() {
        let b = GBuf()
        @Expect(b.deposit(0), 0)
    }
}
