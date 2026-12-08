/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-20
 * @TestCaseName: stdx.contract — 重名：初始值不同（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证：同名辅助变量初始值不同时编译报错
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 两父接口均声明 variable x: Int64，初值分别为 0 与 1 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan has conflicting declarations
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Int64 = 0
]
interface PA {
    func m(): Unit
}

@Contract[
    variable x: Int64 = 1
]
interface PB {
    func m(): Unit
}

@Contract []
public class PC <: PA & PB {
    public init() {}
    public func m(): Unit {}
}

main() {
}
