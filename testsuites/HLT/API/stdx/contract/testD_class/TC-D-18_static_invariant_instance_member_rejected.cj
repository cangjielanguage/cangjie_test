/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-18
 * @TestCaseName: stdx.contract — 可见名称：static 不变式引用实例成员变量（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.2：static invariant 仅可使用静态变量，不得引用实例成员
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 类内声明 static invariant [SI] bal >= 0（bal 为实例成员）并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan static invariant
// ASSERT: scan instance
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    static invariant [SI] bal >= 0
]
public class StaticInvInstanceMember {
    public var bal: Int64 = 0
    public init() {}
}

main() {
}
