/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1565: Float16 常量算术没有 binary16 舍入.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full f16_prec2_eq: const=true, rt=true\nf16_add_inf_eq: const=true, rt=true\n

const func add16(a: Float16, b: Float16): Float16 { return a + b }
const func eq16(a: Float16, b: Float16): Bool { return a == b }

const c_f16_prec2_eq: Bool = eq16(add16(2048.0f16, 1.0f16), 2048.0f16)
const c_f16_add_gt: Bool = add16(65504.0f16, 32.0f16) == add16(65504.0f16, 64.0f16)

const func lshiftU64(a: Int64, b: UInt64): Int64 { return a << b }
// const c_shift_u64 = lshiftU64(1, 0xFFFFFFFFFFFFFFFFu64)

const func sub16(a: Float16, b: Float16): Float16 { a - b }
const func mul16(a: Float16, b: Float16): Float16 { a * b }
const func div16(a: Float16, b: Float16): Float16 { a / b }
const SUB = sub16(2048.0f16, -1.0f16) == 2048.0f16
const MUL = mul16(3.0f16, 0.333251953125f16) == 1.0f16
const DIV = div16(1.0f16, 3.0f16) == 0.333251953125f16
const TINY = div16(0.000000059604644775390625f16, 2.0f16) == 0.0f16

main() {
    if (!(SUB && MUL && DIV && TINY)) { throw Exception("Float16 rounding") }
    let p3: Float16 = 2048.0f16
    let p4: Float16 = 1.0f16
    let r_f16_prec2_eq = (p3 + p4) == 2048.0f16
    let a16: Float16 = 65504.0f16
    let b16: Float16 = 32.0f16
    let c16: Float16 = 64.0f16
    let r_f16_add_gt = (a16 + b16) == (a16 + c16)
    println("f16_prec2_eq: const=${c_f16_prec2_eq}, rt=${r_f16_prec2_eq}")
    println("f16_add_inf_eq: const=${c_f16_add_gt}, rt=${r_f16_add_gt}")
}
