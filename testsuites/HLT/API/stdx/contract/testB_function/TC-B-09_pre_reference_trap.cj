/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-09
 * @TestCaseName: stdx.contract — 函数契约：$pre 引用陷阱——仅记录引用时契约含义反转
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.2：$pre(pt) 对引用类型仅保存引用，出口时引用指向的值已被修改，条件两侧相等导致违反
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明引用陷阱写法 ensures $pre(pt).x < pt.x
 * @Brief: 2. 函数执行 pt.x += 1，入口与出口读到的同一引用的 x 相等
 * @Expect: ContractCheckEnsuresException（$pre 仅记录引用，出口时两侧相等）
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

public class Point {
    public var x: Int64 = 0
    public init(v: Int64) {
        x = v
    }
}

@Contract[
    ensures $pre(pt).x < pt.x
]
func updateTrap(pt: Point): Unit {
    pt.x += 1
}

@Test
class TestPreTrap {
    @TestCase
    func preReferenceIsNotSnapshot() {
        let pt = Point(1)
        var caught = false
        try {
            updateTrap(pt)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
