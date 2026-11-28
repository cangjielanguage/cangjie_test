/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-53
 * @TestCaseName: stdx.contract — 命名冲突：同一类内重复声明辅助变量（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.1：每个类直接声明的辅助变量名必须互不相同
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 同一 @Contract 内声明两条 variable x 并编译
 * @Expect: 编译报错（§3.3.1）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan duplicate abstract variable name `x`
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Int64 = 0
    variable x: Int64 = 1
]
public class DupVariable {
    public init() {}
}

main() {
}
