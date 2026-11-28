/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-10
 * @TestCaseName: stdx.contract — 函数契约：嵌套 $pre 编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.2.2：$pre 表达式不能嵌套
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 声明 ensures r: $pre($pre(x)) < r 并编译
 * @Expect: 编译诊断（规格：$pre 不能嵌套）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan `$pre` cannot be nested
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    ensures r: $pre($pre(x)) < r
]
func nestedPre(x: Int64): Int64 {
    x
}

main() {
}
