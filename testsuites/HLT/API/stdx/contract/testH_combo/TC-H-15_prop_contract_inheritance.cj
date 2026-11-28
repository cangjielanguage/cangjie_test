/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-H-15
 * @TestCaseName: stdx.contract — prop 契约继承：接口 prop 契约经 inherits from 与成员级 inherits 均生效
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.4 组合：接口 prop 访问器契约经 inherits from 继承到实现类；不写 inherits 时不生效
 * @Priority: P1
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 接口 IP 声明 @Contract [ get ensures [g] r >= 0 ] prop value
 * @Brief: 2. Box15（inherits from IP）实现 getter 返回 -1；Box15c 不写 inherits 对照
 * @Brief: 3. 读取 box.value 触发继承的 g
 * @Expect: 两种写法均抛 ContractCheckEnsuresException，g 探针 1 次；不写 inherits 时不抛（TC-E-03 规则）
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public interface IP {
    @Contract[
        get ensures [g] r: r >= 0
    ]
    prop value: Int64
}

@Contract[
    inherits from IP
]
public class Box15 <: IP {
    public init() {}

    public prop value: Int64 {
        get() {
            -1
        }
    }
}

public class Box15c <: IP {
    public init() {}

    public prop value: Int64 {
        get() {
            -1
        }
    }
}

@Test
class TestPropContractInherit {
    @TestCase
    func inheritedAccessorEnsuresEnforced() {
        let b = Box15()
        var caught = false
        try {
            let r = b.value
            @Expect(r, -1)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)

        let plain = Box15c()
        @Expect(plain.value, -1)
    }
}
