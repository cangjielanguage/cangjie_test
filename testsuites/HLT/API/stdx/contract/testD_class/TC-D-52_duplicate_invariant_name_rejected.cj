/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-52
 * @TestCaseName: stdx.contract — 命名冲突：同一类型两条同名 invariant（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.2：类或接口上的不变式命名必须互不相同
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 同一类型声明两条 invariant [I1] 并编译
 * @Expect: 编译报错（§3.3.2）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan duplicate invariant name `I1`
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    invariant [I1] x >= 0
    invariant [I1] x <= 100
]
public class DupInvariant {
    public var x: Int64 = 0
    public init() {}
}

main() {
}
