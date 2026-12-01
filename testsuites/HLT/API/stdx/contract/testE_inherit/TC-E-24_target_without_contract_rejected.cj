/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-24
 * @TestCaseName: stdx.contract — 继承合法性：inherits 目标未携带 @Contract（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证：inherits 的目标类型声明前必须携带 @Contract 块（或自身继承契约），否则编译报错
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. PlainBase 无 @Contract；子类 inherits from PlainBase 并编译
 * @Expect: 编译报错（诊断指向目标类型未携带 @Contract，而非展开顺序/元数据缺失）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan @Contract
// ASSERT: scan-not metadata is unavailable
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

public class PlainBase {
    public init() {}
}

@Contract[
    inherits from PlainBase
]
public class FromPlain <: PlainBase {
    public init() {
        super()
    }
}

main() {
}
