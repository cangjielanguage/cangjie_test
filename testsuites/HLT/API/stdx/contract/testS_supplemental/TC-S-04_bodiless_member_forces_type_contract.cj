/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-S-04
 * @TestCaseName: stdx.contract — 无体成员契约不要求所在类型先携带 @Contract：编译通过
 * @TestCaseType: 功能测试
 * @Design Description: 验证：类、结构体、接口的成员函数使用与顶层函数相同的形式声明契约，不要求所在类型先携带 @Contract 块（的「父类型必须带 @Contract」仅针对 inherits 引用场景）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 接口 I6（不带类型级 @Contract）的成员声明 @Contract [ requires n >= 0 ] func f6(n: Int64): Unit 并编译
 * @Expect: 编译通过（成员契约声明不设类型级前置条件）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output

import stdx.contract.macros.*

public interface I6 {
    @Contract [ requires n >= 0 ]
    func f6(n: Int64): Unit
}

main(): Int64 {
    0
}
