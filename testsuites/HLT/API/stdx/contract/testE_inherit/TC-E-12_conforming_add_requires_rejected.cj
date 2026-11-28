/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-12
 * @TestCaseName: stdx.contract — conforming 违规：重写函数追加 requires（编译报错）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.2：[conforming] 下重写成员函数不能追加 requires（Liskov 前置条件不得强化）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 子类 [conforming] 重写 put 并追加 requires [r3] n < 10 并编译
 * @Expect: 编译报错（§3.4.2：重写不能追加 requires）
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan cannot add a `requires` contract
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract
public open class ConfBase {
    public var amount: Int64 = 0
    public init() {}

    @Contract[
        requires amount >= 0
    ]
    public open func put(n: Int64): Unit {
        amount += n
    }
}

@Contract[
    inherits from ConfBase [conforming]
]
public class ConfAddReq <: ConfBase {
    public init() {
        super()
    }

    @Contract[
        requires [r3] n < 10
    ]
    public func put(n: Int64): Unit {
        amount += n
    }
}

main() {
}
