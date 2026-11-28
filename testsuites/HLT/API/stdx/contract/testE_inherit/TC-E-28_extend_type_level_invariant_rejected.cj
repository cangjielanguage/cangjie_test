/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-28
 * @TestCaseName: stdx.contract — extend：extend 前声明不变式（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.5：extend 声明前的类级 @Contract 不能声明不变式
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. extend A 前的 @Contract 声明 invariant 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan extend type-level contracts cannot declare or inherit invariants
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

public class ExtA28 {
    public init() {}
}

@Contract[
    invariant true
]
extend ExtA28 {
}

main() {
}
