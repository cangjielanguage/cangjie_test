/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-S-03
 * @TestCaseName: stdx.contract — 类级辅助变量初始值类名点号拼写调用成员函数：编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证：variable 声明的初始值不得调用类中的成员函数；类名点号拼写（C5.newValue()）与裸拼写、this 拼写语义相同，同样必须被拒绝
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 类级 @Contract 声明 variable x: Int64 = C5.newValue()（类名点号拼写调用成员函数）并编译
 * @Expect: 编译报错，报错信息含 abstract variable initializer may not read ordinary members
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan abstract variable initializer may not read ordinary members
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract [
    variable x: Int64 = C5.newValue()
]
public class C5 {
    public static var calls: Int64 = 0
    static func newValue(): Int64 { calls += 1; return 5 }
    public func getX(): Int64 { return x }
}

main() {
}
