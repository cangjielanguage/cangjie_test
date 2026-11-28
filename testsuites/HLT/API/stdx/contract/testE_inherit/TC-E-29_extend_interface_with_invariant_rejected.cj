/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-29
 * @TestCaseName: stdx.contract — extend：接口扩展继承含不变式的接口（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.5：接口扩展（extend A <: I）继承接口全部契约时，I 的契约不能包含不变式
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. I29 声明 invariant；extend A <: I29 且 inherits from I29 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan extend
// ASSERT: scan invariant
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

public class ExtA29 {
    public init() {}
}

@Contract[
    invariant [Inv] x >= 0
]
interface I29 {
    func m(): Unit
}

@Contract[
    inherits from I29
]
extend ExtA29 <: I29 {
    public func m(): Unit {}
}

main() {
}
