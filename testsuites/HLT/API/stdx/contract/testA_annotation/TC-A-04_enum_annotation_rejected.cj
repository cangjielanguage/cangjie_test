/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-04
 * @TestCaseName: stdx.contract — 不支持项：enum 前标注契约编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.1.2：不支持为 enum 声明契约（enum 实例属性不可变且构造期无法检查）
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 在 enum 定义前标注 @Contract（含 invariant）并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan @Contract has no effect on enum declarations
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    invariant x > 0
]
public enum AnnoCoin {
    Head | Tail
}

main() {
}
