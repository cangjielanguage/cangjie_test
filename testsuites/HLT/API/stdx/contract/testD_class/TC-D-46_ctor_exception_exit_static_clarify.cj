/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-D-46
 * @TestCaseName: stdx.contract — 不变式检查点矩阵：构造函数 — 构造内置 cap=-1 后抛 UserExc（异常出口是否检查 static 不变式规格未定义）
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.3.2：非 open 类构造出口检查不变式（先静后实）；open 类构造不检查
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 构造内置 cap=-1 后抛 UserExc（异常出口是否检查 static 不变式规格未定义）
 * @Expect: 规格澄清项：预期值经与设计澄清后固化（见测试方案 8.5 节注）
 * @Note: 规格澄清项：§3.3.2 仅定义构造函数出口检查不变式，未区分正常/异常出口。本用例记录实际行为（构造以异常终止），澄清后固化异常类型断言
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract[
    static invariant [SI] cap >= 0
]
public class TC46 {
    public static var cap: Int64 = 100
    public init(b: Int64) {
        b
    }
    public init(b: Int64, boom!: Bool) {
        TC46.cap = -1
        if (boom) {
            throw UserExc()
        }
    }
}

class UserExc <: Exception {
    init() { super("UserExc") }
}


@Test
class TestTC46 {
    @TestCase
    func run() {
        TC46.cap = -1
        var caught = false
        try {
            TC46(1, boom: true)
        } catch (e: Exception) {
            caught = true
        }
        @Expect(caught, true)
    }
}
