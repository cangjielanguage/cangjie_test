/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-21
 * @TestCaseName: stdx.contract — 重名：泛型父类型不同实例化贡献同名辅助变量（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.2：泛型父类型以不同类型参数实例化后，同名辅助变量类型不同，编译报错
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 泛型接口 GA<T> 声明 variable x: Option<T> = None
 * @Brief: 2. 子类同时实现 GA<Int64> 与 GA<String> 并编译
 * @Expect: 编译报错（实例化后类型不同，§3.4.2）
 * @Note: 规格场景为同一泛型接口的不同实例化（GA<Int64> 与 GA<String>）；单文件以两个独立接口近似等价的冲突构造
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan has conflicting declarations
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    variable x: Option<Int64> = None
]
interface GAux {
    func m(): Unit
}

@Contract[
    variable x: Option<String> = None
]
interface GStr {
    func m(): Unit
}

public class GClash <: GAux & GStr {
    public init() {}
}

main() {
}
