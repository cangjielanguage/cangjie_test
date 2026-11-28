/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-20
 * @TestCaseName: stdx.contract — 可见名称：static 不变式引用实例辅助变量（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.1/§3.3.2：static invariant 不得引用实例辅助变量
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 类级 variable x（实例）+ static invariant [SI] x > 0 并编译
 * @Expect: 编译报错（§3.3.1/3.3.2）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan cannot be accessed from a `static invariant`
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Int64 = 1
    static invariant [SI] x > 0
]
public class StaticInvInstanceAux {
    public init() {}
}

main() {
}
