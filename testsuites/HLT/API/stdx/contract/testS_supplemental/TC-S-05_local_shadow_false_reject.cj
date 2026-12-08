/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-S-05
 * @TestCaseName: stdx.contract — 函数体局部变量与函数级辅助变量同名：编译通过
 * @TestCaseType: 功能测试
 * @Design Description: 验证：契约表达式的可见名称不包括函数体内声明的局部变量，局部变量与辅助变量同名时两作用域天然不相交，该写法合法；函数体读局部变量，契约表达式读辅助变量
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 函数契约声明 variable n: Int64 = 1，函数体内 var n = 5（局部与辅助变量同名）并编译
 * @Expect: 编译通过（契约表达式作用域不含函数体局部变量）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output

import stdx.contract.macros.*

@Contract [
    variable n: Int64 = 1
    ensures r: r > 0
]
public func shadowLocal(): Int64 {
    var n = 5
    return n
}

main(): Int64 {
    0
}
