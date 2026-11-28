/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-01
 * @TestCaseName: stdx.contract — API 文档：顶层 public 函数契约应出现在文档中
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.9：顶层 public 函数的契约应体现在 API 文档中，被所有用户感知
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明顶层 public 函数 f 并携带契约
 * @Brief: 2. 编译运行冒烟验证契约代码合法可用
 * @Expect: 出现在 API 文档
 * @Note: API 文档呈现验证依赖文档生成管道（--output-type=staticlib + 文档导出）；本用例在 HLT 框架内以编译+运行冒烟锁定契约代码本身合法可用，文档产物比对由文档专项管道执行
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    requires n > 0
    ensures r: r > 0
]
public func pubFunc(n: Int64): Int64 {
    n
}

@Test
class TestDocPublic {
    @TestCase
    func toplevelPublicContractCompilesAndRuns() {
        @Expect(pubFunc(1), 1)
    }
}
