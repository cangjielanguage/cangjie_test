/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-S-02
 * @TestCaseName: stdx.contract — extend 继承契约的父→子参数名按位重命名：合法改参名编译通过
 * @TestCaseType: 功能测试
 * @Design Description: 验证：extend 成员实现接口函数时可合法修改参数名（重写按类型匹配，参数名不受限），继承来的契约须按位重命名为成员参数名后生效，与普通类的继承规则相同
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 接口 I2 的 foo(n: Int64) 带 requires n >= 0；extend Int64 <: I2 且 inherits from I2
 * @Brief: 2. extend 成员以 foo(x: Int64) 实现接口函数并编译
 * @Expect: 编译通过（extend 继承契约与普通类同规则）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output

import stdx.contract.macros.*

@Contract []
public interface I2 {
    @Contract [ requires n >= 0 ]
    func foo(n: Int64): Unit
}

@Contract [
    inherits from I2
]
extend Int64 <: I2 {
    public func foo(x: Int64): Unit { println(x) }
}

main(): Int64 {
    0
}
