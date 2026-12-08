/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-S-01
 * @TestCaseName: stdx.contract — 函数级辅助变量与全局变量同名：函数体读全局返回全局值
 * @TestCaseType: 功能测试
 * @Design Description: 验证：函数级辅助变量与全局变量同名时，函数体业务代码对全局变量的读取不受契约影响，返回全局值；契约检查开启与否均不影响程序功能
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 顶层全局 g=42；函数契约声明 variable g=1（与全局同名），函数体 return g
 * @Brief: 2. 运行打印函数体读到的值
 * @Expect: 编译通过；运行后 readGlobal 读到全局值 42
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run_stdx %output %run_args | compare %f
// ASSERT: scan readGlobal=42

import stdx.contract.macros.*

public var g: Int64 = 42

@Contract [
    variable g: Int64 = 1
    ensures r: r >= 0
]
public func readGlobal(): Int64 {
    return g
}

main(): Int64 {
    let r = readGlobal()
    println("readGlobal=${r} global=${g}")
    0
}
