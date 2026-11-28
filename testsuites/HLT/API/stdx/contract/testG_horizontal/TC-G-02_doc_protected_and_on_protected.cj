/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-02
 * @TestCaseName: stdx.contract — API 文档：protected 成员契约与 on_protected 不变式应出现在文档中
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.9：protected 成员函数的契约、on_protected 不变式应体现在 API 文档中
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 类声明 on_protected 不变式与 protected 成员契约
 * @Brief: 2. 编译运行冒烟
 * @Expect: 出现
 * @Note: API 文档呈现验证依赖文档生成管道（--output-type=staticlib + 文档导出）；本用例在 HLT 框架内以编译+运行冒烟锁定契约代码本身合法可用，文档产物比对由文档专项管道执行
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    on_protected invariant [I] bal >= 0
]
public class DocProtected {
    public var bal: Int64 = 0
    public init() {}

    protected func protOp(): Int64 {
        0
    }

    @Contract[
        ensures r: r >= 0
    ]
    protected func protGet(): Int64 {
        0
    }
}

@Test
class TestDocProtected {
    @TestCase
    func protectedContractCompilesAndRuns() {
        let c = DocProtected()
        @Expect(c.protGet(), 0)
    }
}
