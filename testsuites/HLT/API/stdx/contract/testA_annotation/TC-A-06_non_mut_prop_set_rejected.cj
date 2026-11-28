/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-06
 * @TestCaseName: stdx.contract — 不支持项：非 mut prop 上声明 set 契约块编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.4：set 契约块仅允许用于 mut prop
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 在非 mut prop 的契约中声明 set 子句并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan `set` clauses are only allowed on `mut prop`
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract
public class NonMutPropHost {
    private var stored: Int64 = 0
    public init() {}

    @Contract[
        get ensures r: r == stored
        set requires value >= 0
    ]
    public prop value: Int64 {
        get() {
            stored
        }
    }
}

main() {
}
