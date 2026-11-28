/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-G-07
 * @TestCaseName: stdx.contract — 递归：包装模式仅最外层 1 次检查
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.8：带契约函数调用私有递归函数时，仅最外层调用检查契约
 * @Priority: P2
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 公有函数带 requires（含探针），调用私有递归函数 _recurse
 * @Brief: 2. 以 arg=3 调用（内部 4 层递归）
 * @Expect: 仅最外层 1 次检查
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

var probeCount: Int64 = 0

func probe(b: Bool): Bool {
    probeCount += 1
    b
}

@Contract[
    requires probe(arg >= 0)
]
func wrapper(arg: Int64): Unit {
    recurseInner(arg)
}

private func recurseInner(arg: Int64): Unit {
    if (arg > 0) {
        recurseInner(arg - 1)
    }
}

@Test
class TestWrapperMode {
    @TestCase
    func onlyOuterChecked() {
        probeCount = 0
        wrapper(3)
        @Expect(probeCount, 1)
    }
}
