/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-A-05
 * @TestCaseName: stdx.contract — 标注位置：mut prop 前标注 get + set 契约块编译通过且双向生效
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.4：mut prop 前的 @Contract 可同时携带 get 与 set 子句
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. mut prop 前声明 get ensures 与 set requires
 * @Brief: 2. 合法写入后读取，getter 的 ensures 成立
 * @Brief: 3. 以负值写入，setter 的 requires 违反应抛 Requires 异常
 * @Expect: 编译通过
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
public class AnnoPropHost {
    private var stored: Int64 = 0
    public init() {}

    @Contract[
        get ensures r: r == stored
        set requires value >= 0
    ]
    public mut prop value: Int64 {
        get() {
            stored
        }
        set(v) {
            stored = v
        }
    }
}

@Test
class TestMutPropAnno {
    @TestCase
    func mutPropGetSetEnforced() {
        let host = AnnoPropHost()
        host.value = 1
        @Expect(host.value, 1)

        var caught = false
        try {
            host.value = -1
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
