/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-08
 * @TestCaseName: stdx.contract — 不支持项：foreign 函数前标注契约编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.1.7：不支持在 foreign 函数上声明契约（外部实现无仓颉体可展开）
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 在 foreign 函数前标注 @Contract 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan contracts are not supported on foreign functions
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    requires a >= 0
]
foreign func f(a: Int64): Int64

main() {
}
