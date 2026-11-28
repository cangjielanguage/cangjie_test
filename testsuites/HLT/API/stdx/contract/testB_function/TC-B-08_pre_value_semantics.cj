/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/*
 * @TestCaseID: TC-B-08
 * @TestCaseName: stdx.contract — 函数契约：$pre 值类型语义——入口快照旧值
 * @TestCaseType: 功能测试
 * @Design Description: 验证 §3.2.2：$pre(pt.x) 在函数入口求值记录旧值，出口与当前值比较
 * @Priority: P0
 * @Condition: 仓颉工具链及 stdx.contract 扩展库已安装；以 contract_check=on 编译并运行
 * @Brief: 1. 声明契约 ensures pt.x > $pre(pt.x)，函数执行 pt.x += 1
 * @Brief: 2. 输入 pt.x=1 调用，出口 2 > 1 成立
 * @Expect: 通过（$pre 在入口求得 1）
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
    ensures pt.x > $pre(pt.x)
]
func update(pt: Point): Unit {
    pt.x += 1
}

@Test
class TestPreValue {
    @TestCase
    func preRecordsOldValue() {
        let pt = Point(1)
        update(pt)
        @Expect(pt.x, 2)
    }
}
