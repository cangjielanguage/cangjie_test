/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-07
 * @TestCaseName: stdx.contract — 不支持项：const 函数前标注契约编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.1.6：不支持在 const 函数上声明契约（编译期求值与运行时调用双形态无法统一检查）
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 在 const 函数前标注 @Contract 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan function contract requires an ordinary, non-const function
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    requires n > 0
]
public const func constFn(n: Int64): Int64 {
    n
}

main() {
}
