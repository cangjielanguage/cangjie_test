/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-32
 * @TestCaseName: stdx.contract — extend：沿用类中已有实现的函数不可继承/修改契约（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证：接口要求的函数已由 A 实现（未写入 extend 块）时，不能继承或修改该函数在 A 上的契约（extend 取不到目标类成员表，由编译器 extend 遮蔽规则兜底拦截）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. I32 成员带契约；A32 已实现该函数；extend A32 <: I32 块内尝试对该函数 inherits 并编译
 * @Expect: 编译报错（cjc 遮蔽规则兜底：extend member 'foo' is not allowed to shadow members of 'Class-A32'）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan extend member 'foo' is not allowed to shadow
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract
public interface I32 {
    @Contract[
        requires [r1] x > 0
    ]
    func foo(x: Int64): Unit
}

public class A32 {
    public init() {}

    public func foo(x: Int64): Unit {
        x
    }
}

@Contract[
    inherits from I32
]
extend A32 <: I32 {
    @Contract[
        inherits requires I32.r1
    ]
    public func foo(x: Int64): Unit {
        x
    }
}

main() {
}
