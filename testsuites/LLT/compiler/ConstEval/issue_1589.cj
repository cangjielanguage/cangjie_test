/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1589: 常量函数类型测试缺失型变关系.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full const: is=true as=1 match=1 | rt: is=true as=1 match=1\n

open class Base {
    public const init() {}
}
class Sub <: Base {
    public const init() {}
}

const func checkIs(x: Any): Bool { x is (Sub) -> Base }
const func checkAs(x: Any): Int64 {
    match (x as (Sub) -> Base) {
        case Some(_) => 1
        case None => 0
    }
}
const func checkMatch(x: Any): Int64 {
    match (x) {
        case _: (Sub) -> Base => 1
        case _ => 0
    }
}
const func mkFn(): (Base) -> Sub { { _: Base => Sub() } }

const C_IS: Bool = checkIs(mkFn())
const C_AS: Int64 = checkAs(mkFn())
const C_MATCH: Int64 = checkMatch(mkFn())

main() {
    var f: (Base) -> Sub = { _: Base => Sub() }
    let a: Any = f
    println("const: is=${C_IS} as=${C_AS} match=${C_MATCH} | rt: is=${checkIs(a)} as=${checkAs(a)} match=${checkMatch(a)}")
}
