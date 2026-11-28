/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-24
 * @TestCaseName: stdx.contract — 函数契约：泛型函数 throws 引用类型参数
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.3：throws 的 type 位置可引用函数的类型参数
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明泛型 pick<T>（T <: Exception）：throws [t] T if !useFirst，函数体恒抛 OtherExc
 * @Brief: 2. T=MyExc 实例化、useFirst=false：OtherExc 非 T 子类型
 * @Brief: 3. 对照 useFirst=true 与函数体改抛 MyExc 两种通过路径
 * @Expect: ContractCheckThrowsException（OtherExc 非 T=MyExc 的子类型）；useFirst=true 时通过；函数体改为 throw MyExc() 且 useFirst=false 时通过
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx -lstdx.contract.runtime %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import stdx.contract.macros.*

open class MyExc <: Exception {
    init() { super("MyExc") }
}
class SubExc <: MyExc {
    init() { super() }
}
class OtherExc <: Exception {
    init() { super("OtherExc") }
}
class UserExc <: Exception {
    init() { super("UserExc") }
}

@Contract[
    throws [t] T if !useFirst
]
func pick<T>(useFirst!: Bool): T where T <: Exception {
    throw OtherExc()
}

@Contract[
    throws [t] T if !useFirst
]
func pickRight<T>(useFirst!: Bool): T where T <: Exception {
    throw MyExc()
}

@Test
class TestGenericThrows {
    @TestCase
    func typeParameterInThrows() {
        var caught = false
        try {
            let r = pick<MyExc>(useFirst: false)
            @Expect(r, 0)
        } catch (e: ContractCheckThrowsException) {
            caught = true
        }
        @Expect(caught, true)

        caught = false
        try {
            let r = pick<MyExc>(useFirst: true)
            @Expect(r, 0)
        } catch (e: OtherExc) {
            caught = true
        }
        @Expect(caught, true)

        caught = false
        try {
            let r = pickRight<MyExc>(useFirst: false)
            @Expect(r, 0)
        } catch (e: MyExc) {
            caught = true
        }
        @Expect(caught, true)
    }
}
