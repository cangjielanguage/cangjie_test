/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-30
 * @TestCaseName: stdx.contract — extend：接口扩展实现含类级辅助变量的接口（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证：extend A <: I 时继承接口 I 不能包含类级辅助变量
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. I30 声明 variable；extend A <: I30 并编译
 * @Expect: 编译报错，报错信息含 extend 不得声明或继承类级辅助变量（extend type-level contracts cannot declare or inherit abstract variables）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan extend type-level contracts cannot declare or inherit abstract variables
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

public class ExtA30 {
    public init() {}
}

@Contract[
    variable total: Int64 = 0
]
interface I30 {
    func m(): Unit
}

@Contract []
extend ExtA30 <: I30 {
    public func m(): Unit {}
}

main() {
}
