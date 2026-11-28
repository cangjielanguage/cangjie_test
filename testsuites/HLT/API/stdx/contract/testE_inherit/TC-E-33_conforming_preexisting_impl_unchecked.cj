/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-33
 * @TestCaseName: stdx.contract — extend：[conforming] 沿用已有实现的函数不检查 conforming
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4.5：接口扩展并继承全部接口契约时，沿用类里已有实现的函数不检查 [conforming] 条件
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. I33 无契约要求函数 foo；A33 已实现 foo；extend A33 <: I33 标注 [conforming] 继承
 * @Brief: 2. 调用 foo 验证合法通过
 * @Expect: 不检查其 conforming（合法通过，§3.4.5）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public interface I33 {
    func foo(x: Int64): Unit
}

public class A33 {
    public init() {}

    public func foo(x: Int64): Unit {
        x
    }
}

@Contract[
    inherits from I33 [conforming]
]
extend A33 <: I33 {
}

@Test
class TestConformingPreexisting {
    @TestCase
    func preexistingImplNotConformingChecked() {
        let a = A33()
        a.foo(0)
        a.foo(-1)
    }
}
