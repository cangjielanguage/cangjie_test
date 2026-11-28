/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-13
 * @TestCaseName: stdx.contract — 不支持项：声明了类级辅助变量的接口由 enum 实现编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.1.2：类级辅助变量必须被继承，声明了类级辅助变量的接口不能由 enum 实现
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 声明带 variable 的接口 IWithAux
 * @Brief: 2. 以 enum 实现该接口并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan abstract variable
// ASSERT: scan enum
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable total: Int64 = 0
]
interface IWithAux {
    func tick(): Unit
}

public enum AuxCoin <: IWithAux {
    Head | Tail;

    public func tick(): Unit {}
}

main() {
}
