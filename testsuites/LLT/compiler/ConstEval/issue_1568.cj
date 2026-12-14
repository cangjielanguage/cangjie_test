/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1568: 常量类型判断遗漏实现接口.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full const: RC1=true RC2=true RE=true RS=true RI=true | RM_C=1 RM_S=1 RM_E=1\nrt:    RC1=true RC2=true RE=true RS=true RI=true | RM_C=1 RM_S=1 RM_E=1\n

interface I {
    const func foo(): Int64 { 1 }
}
interface I2 {}
open class C <: I {
    const C() {}
}
extend C <: I2 {}
enum E <: I {
    | EA
    const func f(): Int64 { 2 }
}
struct S <: I {
    const S() {}
}
extend Int64 <: I {}

const func isI(x: Any): Bool { x is I }
const func isI2(x: Any): Bool { x is I2 }
const func asI(x: Any): Int64 {
    match (x) {
        case v: I => v.foo()
        case _ => -1
    }
}

const RC1 = isI(C())
const RC2 = isI2(C())
const RE = isI(EA)
const RS = isI(S())
const RI = isI(1)
const RM_C = asI(C())
const RM_S = asI(S())
const RM_E = asI(EA)

main() {
    println("const: RC1=${RC1} RC2=${RC2} RE=${RE} RS=${RS} RI=${RI} | RM_C=${RM_C} RM_S=${RM_S} RM_E=${RM_E}")
    println("rt:    RC1=${isI(C())} RC2=${isI2(C())} RE=${isI(EA)} RS=${isI(S())} RI=${isI(1)} | RM_C=${asI(C())} RM_S=${asI(S())} RM_E=${asI(EA)}")
}
