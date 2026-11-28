/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-14
 * @TestCaseName: stdx.contract — 不支持项：同一 prop 的 getter 上同种契约命名重复编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.4：同一属性的 getter 上 requires、ensures、throws 各自命名必须互不相同
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. mut prop 的契约中声明两条同名 requires [r1] 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan duplicate contract name `r1` on the same callable
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract
public class DupNameProp {
    private var stored: Int64 = 0
    public init() {}

    @Contract[
        get requires [r1] stored >= 0
        get requires [r1] stored <= 100
    ]
    public mut prop value: Int64 {
        get() {
            stored
        }
        set(v) {
            stored = v
        }
    }
}

main() {
}
