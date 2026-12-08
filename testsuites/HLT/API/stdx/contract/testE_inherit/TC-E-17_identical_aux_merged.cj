/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-17
 * @TestCaseName: stdx.contract — 重名：双路径同名且声明完全一致（合法合并）
 * @TestCaseType: 功能测试
 * @Design Description: 验证：多路径继承同名辅助变量，类型相同、同 static/实例、初值相同时合法合并，只占一个名字
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 两父接口均声明 variable x: Int64 = 5（完全一致）
 * @Brief: 2. 子类双继承，契约引用 x
 * @Expect: 合法合并，只占一个名字
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    variable x: Int64 = 5
]
interface MA {
    func get(): Int64
}

@Contract[
    variable x: Int64 = 5
]
interface MB {
    func get(): Int64
}

@Contract []
public class MC <: MA & MB {
    public init() {}

    @Contract[
        ensures r: r == x
    ]
    public func get(): Int64 {
        5
    }
}

@Test
class TestMergedAux {
    @TestCase
    func identicalAuxMerged() {
        let c = MC()
        @Expect(c.get(), 5)
    }
}
