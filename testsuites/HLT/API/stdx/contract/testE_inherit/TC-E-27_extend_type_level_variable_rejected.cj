/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-27
 * @TestCaseName: stdx.contract — extend：extend 前声明类级 variable（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.5：extend 声明前的类级 @Contract 不能声明类级辅助变量
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. extend A 前的 @Contract 声明 variable x 并编译
 * @Expect: 编译报错（§3.4.5）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan extend type-level contracts cannot declare or inherit abstract variables
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

public class ExtA27 {
    public init() {}
}

@Contract[
    variable x: Int64 = 0
]
extend ExtA27 {
}

main() {
}
