/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-17
 * @TestCaseName: stdx.contract — 可见名称：static 函数 @ghost 写实例辅助变量（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.3：位于 static 成员函数的 @ghost 仅可读写 static 辅助变量
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 类级实例 variable x + static 函数体内 @ghost (x = 1) 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan instance auxiliary variable
// ASSERT: scan @ghost
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Int64 = 0
]
public class StaticGhostInstAux {
    public init() {}

    public static func mutate(): Unit {
        @ghost (
            x = 1
        )
    }
}

main() {
}
