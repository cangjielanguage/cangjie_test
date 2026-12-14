/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1567: Float64 幂的 Int64 指数丢失奇偶性.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full A: const=-1.000000, rt=-1.000000\nB: const=-1.000000, rt=-1.000000\nC: const=-inf, rt=-inf\nD: const=-1.000000, rt=-1.000000\n

const func cp(x: Float64, y: Int64): Float64 { return x ** y }
func rp(x: Float64, y: Int64): Float64 { return x ** y }

const A = cp(-1.0, 9007199254740993)
const B = cp(-1.0, -9007199254740993)
const C = cp(-0.0, -9007199254740993)
const D = cp(-1.0, 9223372036854775807)

main() {
    println("A: const=${A}, rt=${rp(-1.0, 9007199254740993)}")
    println("B: const=${B}, rt=${rp(-1.0, -9007199254740993)}")
    println("C: const=${C}, rt=${rp(-0.0, -9007199254740993)}")
    println("D: const=${D}, rt=${rp(-1.0, 9223372036854775807)}")
}
