/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-21
 * @TestCaseName: stdx.contract — 函数契约：契约表达式引用函数体局部变量编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.2.1：契约表达式位置不可见函数体内声明的局部变量
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 声明 ensures r == tmp，tmp 为函数体内声明的局部变量并编译
 * @Expect: 编译诊断（契约位置不可见局部变量，§3.2.1）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan tmp
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    ensures r == tmp
]
func useLocal(): Int64 {
    let tmp = 1
    tmp
}

main() {
}
