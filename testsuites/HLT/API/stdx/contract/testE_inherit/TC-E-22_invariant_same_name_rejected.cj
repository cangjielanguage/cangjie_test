/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-E-22
 * @TestCaseName: stdx.contract — 重名：多路径继承同名 invariant（编译报错，重命名可规避）
 * @TestCaseType: 负面测试
 * @Design Description: 验证 §3.4.2：多路径继承同名不变式（非共同祖先）编译报错，可用 inherits invariant <new> = <T>.<name> 重命名规避（规避侧运行语义见 TC-E-09）
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译
 * @Brief: 1. 两父类型各声明 invariant [I1]，子类直接双继承并编译
 * @Expect: 第一步编译报错；规避后编译通过，破坏 I2 → 抛 ContractCheckInvariantException
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan I1
// ASSERT: scan rename
// ASSERT: scan-not core dumped

import stdx.contract.macros.*

@Contract[
    invariant [I1] probeA() >= 0
]
public interface PIa {
    func m(): Unit
}

func probeA(): Int64 {
    0
}

@Contract[
    invariant [I1] probeB() >= 0
]
public interface PIb {
    func m(): Unit
}

func probeB(): Int64 {
    0
}

@Contract[
    inherits from PIa
    inherits from PIb
]
public class PIClash <: PIa & PIb {
    public init() {}
    public func m(): Unit {}
}

main() {
}
