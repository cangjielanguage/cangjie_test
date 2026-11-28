/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-23
 * @TestCaseName: stdx.contract — 重名：多来源同名函数契约（编译报错，重命名可规避）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.2：多来源同名函数契约编译报错，可用成员级 <new> = <T>.<name> 重命名规避（规避侧运行语义见 TC-E-10）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 两父类型该成员各声明 requires [r1]，子类双继承并编译
 * @Expect: 第一步编译报错；规避后编译通过，违反 r2 → 抛 ContractCheckRequiresException
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan both declare contract `r1`
// ASSERT: scan rename
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract
public interface RIa {
    @Contract[
        requires [r1] n > 0
    ]
    func deposit(n: Int64): Int64
}

@Contract
public interface RIb {
    @Contract[
        requires [r1] n > 0
    ]
    func deposit(n: Int64): Int64
}

@Contract[
    inherits from RIa
    inherits from RIb
]
public class RClash <: RIa & RIb {
    public init() {}
    public func deposit(n: Int64): Int64 {
        n
    }
}

main() {
}
