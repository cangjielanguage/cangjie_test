/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-04
 * @TestCaseName: stdx.contract — API 文档：package 级与涉及 private 成员的契约不出现
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.1.9：package 级以及涉及 private 成员的契约仅用于包内测试，不应体现在 API 文档中
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明 package 级函数契约与引用 private 成员的类内契约
 * @Brief: 2. 编译运行冒烟验证功能正常
 * @Expect: 不出现
 * @Note: API 文档呈现验证依赖文档生成管道（--output-type=staticlib + 文档导出）；本用例在 HLT 框架内以编译+运行冒烟锁定契约代码本身合法可用，文档产物比对由文档专项管道执行
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    requires n > 0
]
func pkgFunc(n: Int64): Int64 {
    n
}

@Contract[
    invariant [I] secret >= 0
]
public class DocPrivate {
    private var secret: Int64 = 0
    public init() {}

    public func get(): Int64 {
        0
    }
}

@Test
class TestDocHidden {
    @TestCase
    func packageAndPrivateContractsCompileAndRun() {
        @Expect(pkgFunc(1), 1)
        let c = DocPrivate()
        @Expect(c.get(), 0)
    }
}
