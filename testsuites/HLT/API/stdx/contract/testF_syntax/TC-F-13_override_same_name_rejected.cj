/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-F-13
 * @TestCaseName: stdx.contract — 命名规则：重写函数契约命名与父类同种契约同名（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.2.5：重写函数上新声明的契约命名不得与父类该函数上同种契约的命名相同（继承该名称时除外，见 TC-F-14）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 父类成员声明 requires [r1]；子类重写并重新声明 requires [r1] 并编译
 * @Expect: 编译报错
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan `r1`
// ASSERT: scan override
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract
public open class NameBase {
    public init() {}

    @Contract[
        requires [r1] x > 0
    ]
    public open func f(x: Int64): Unit {
        x
    }
}

@Contract
public class NameSub <: NameBase {
    public init() {
        super()
    }

    @Contract[
        requires [r1] x > 0
    ]
    public func f(x: Int64): Unit {
        x
    }
}

main() {
}
