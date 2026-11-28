/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-13
 * @TestCaseName: stdx.contract — conforming 违规：新不变式引用继承来的辅助变量（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.2：[conforming] 新声明的不变式只能引用新添加的辅助变量和类成员变量
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 父类型声明 variable base；子类 [conforming] 新不变式引用 base 并编译
 * @Expect: 编译报错（只能引用新添加的辅助变量和类成员变量）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan may only reference newly added abstract variables and member variables
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable base: Int64 = 0
]
public open class ConfAuxBase {
    public init() {}
}

@Contract[
    inherits from ConfAuxBase [conforming]
    variable extra: Int64 = 0
    invariant [InvB] base >= 0
]
public class ConfInvAux <: ConfAuxBase {
    public init() {
        super()
    }
}

main() {
}
