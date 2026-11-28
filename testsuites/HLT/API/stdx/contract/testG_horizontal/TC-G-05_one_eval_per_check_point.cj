/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-05
 * @TestCaseName: stdx.contract — 求值次数：每契约子句每检查点恰求值 1 次
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.5：检查开启时每个契约子句在其检查点求值一次；invariant 在成员调用前后各求值一次
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类不变式与成员 requires/ensures 均埋入计数探针
 * @Brief: 2. 调用一次成员函数，核对各计数
 * @Expect: 计数精确匹配
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var probeCount: Int64 = 0

func probe(b: Bool): Bool {
    probeCount += 1
    b
}

@Contract[
    invariant [I] probe(bal >= 0)
]
public class EvalCount {
    public var bal: Int64 = 0
    public init() {}

    @Contract[
        requires probe(n >= 0)
        ensures r: probe(r >= 0)
    ]
    public func run(n: Int64): Int64 {
        n
    }
}

@Test
class TestEvalCount {
    @TestCase
    func eachClauseOncePerCheckPoint() {
        let c = EvalCount()
        probeCount = 0
        @Expect(c.run(1), 1)
        @Expect(probeCount, 4)
    }
}
