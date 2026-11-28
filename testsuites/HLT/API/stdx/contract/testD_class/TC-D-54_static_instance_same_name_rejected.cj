/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-54
 * @TestCaseName: stdx.contract — 命名冲突：static 与实例辅助变量同名（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.1：static 与实例辅助变量不得同名
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 同一类声明 variable x 与 static variable x 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan collides with the storage of another `variable` clause
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Int64 = 0
    static variable x: Int64 = 1
]
public class StaticInstClash {
    public init() {}
}

main() {
}
