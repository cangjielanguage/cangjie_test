/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-08
 * @TestCaseName: stdx.contract — 辅助变量引用物：初值引用其后声明的辅助变量（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.1：variable 声明初值仅可引用此前已初始化的辅助变量
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 声明 variable a: Int64 = b 与 variable b: Int64 = 0 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan abstract variable initializer may only reference earlier abstract variables with initial values
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable a: Int64 = b
    variable b: Int64 = 0
]
public class InitRefLater {
    public init() {}
}

main() {
}
