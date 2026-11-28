/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-12
 * @TestCaseName: stdx.contract — 辅助变量引用物：构造 @ghost 块调用成员函数（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.3.1：构造函数 @ghost 块不得调用类中的成员函数
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 构造函数 @ghost 块内调用 this.calc() 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan member function
// ASSERT: scan @ghost
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable count: Int64
]
public class CtorGhostCall {
    public init() {
        @ghost (
            count = this.calc()
        )
    }

    public func calc(): Int64 {
        1
    }
}

main() {
}
