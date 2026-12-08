/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-35
 * @TestCaseName: stdx.contract — 继承：源码声明顺序反置（子类先于父接口），全新目录首次编译报错
 * @TestCaseType: 负面测试
 * @Design Description: 验证：同包内类级辅助变量的自动继承要求父类型先于当前类型展开；子类在源文件中先于父接口声明时，全新目录首次编译会因接口生成的抽象属性未被实现而由编译器报错
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 子类（带 @Contract []）写在源文件前部，父接口（带 variable）写在后部
 * @Brief: 2. 全新目录中首次编译（确保无 target/contract_meta 残留），编译应报 missing abstract modifier
 * @Expect: 编译报错，报错信息含 missing abstract modifier（父类型未先于子类型展开，辅助变量抽象属性未实现）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan missing abstract modifier
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract []
public class ChildBeforeParent <: IParentLate {
    public init() {}
    public func m(): Unit {}
    @Contract[ requires [r] base >= 0 ]
    public func useBase(): Int64 { 0 }
}

@Contract[
    variable base: Int64 = 0
]
interface IParentLate {
    func m(): Unit
}

main() {
}
