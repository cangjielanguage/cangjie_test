/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-09
 * @TestCaseName: stdx.contract — 不支持项：@C 互操作类型前标注契约编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证：不支持在互操作类型（@C 修饰）上声明契约
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 在 @C 修饰的类型前标注 @Contract 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan @Contract is not supported on
// ASSERT: scan interop types
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    invariant v >= 0
]
@C
public struct InteropS {
    public var v: Int64 = 0
    public init() {}
}

main() {
}
