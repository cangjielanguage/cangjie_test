/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-25
 * @TestCaseName: stdx.contract — 继承合法性：inherits 目标非直接父类型（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.1：inherits 的目标必须是声明类型的直接父类或直接实现接口
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. RootBase 带契约；MidBase <: RootBase；LeafIndirect <: MidBase 但 inherits from RootBase（间接祖先）并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan does not match a declared parent type
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    invariant [I] x >= 0
]
public open class RootBase {
    public var x: Int64 = 0
    public init() {}
}

public open class MidBase <: RootBase {
    public init() {
        super()
    }
}

@Contract[
    inherits from RootBase
]
public class LeafIndirect <: MidBase {
    public init() {
        super()
    }
}

main() {
}
