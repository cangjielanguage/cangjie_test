/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-13
 * @TestCaseName: stdx.contract — 辅助变量类型限制：类型与所在类型完全相同（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.1：辅助变量类型不得与所在类型完全相同
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. class Node 内声明 variable x: Node 并编译
 * @Expect: 编译报错（不得与所在类型完全相同）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan cannot use the enclosing type
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Node
]
public class Node {
    public init() {}
}

main() {
}
