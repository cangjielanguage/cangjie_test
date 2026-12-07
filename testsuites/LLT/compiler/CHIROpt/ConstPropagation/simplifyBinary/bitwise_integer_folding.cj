// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %cmp_opt -O0 %f -o %output.O0
// EXEC: %run %run_opt %output.O0 %run_args
// EXEC: %compiler %cmp_opt -O2 %enableConstPropagation %dumpCHIRDebug %f -o %output
// EXEC: %python pick_defination.py %chilDebugFileDIR/[0-9]*_ConstantPropagation.chirtxt "Func @_CN7default3fooHv" | compare %f
// EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -Os %f -o %output.Os
// EXEC: %run %run_opt %output.Os %run_args
// ASSERT: scan Constant(-6i)
// ASSERT: scan-not LShift(
// ASSERT: scan-not RShift(
// ASSERT: scan-not BitAnd(
// ASSERT: scan-not BitOr(
// ASSERT: scan-not BitXor(

// Exercise all five bitwise operators, including shifts with unsigned counts.
func foo(): Int64 {
    let a: Int64 = -3
    let b: Int64 = -5
    let c: Int64 = 6
    let d: Int64 = 3
    let leftCount: UInt8 = 2
    let rightCount: UInt64 = 1
    return (((a << leftCount) & b) | (c ^ d)) >> rightCount
}

func checkSigned(): Bool {
    let value: Int64 = -3
    let mask: Int64 = 5
    let count: Int8 = 1
    let zero: UInt8 = 0
    let narrow: Int8 = -3
    let narrowMask: Int8 = 5
    return (value << count) == -6 && (value << zero) == -3 &&
        (value & mask) == 5 && (value | mask) == -3 && (value ^ mask) == -8 &&
        (narrow << 1u8) == -6 && (narrow & narrowMask) == 5 &&
        (narrow | narrowMask) == -3 && (narrow ^ narrowMask) == -8
}

func checkUnsigned(): Bool {
    let value: UInt64 = 9223372036854775808
    let mask: UInt64 = 3
    let count: UInt8 = 1
    let narrow: UInt8 = 128
    let narrowMask: UInt8 = 3
    return (value << count) == 0 && (value & mask) == 0 &&
        (value | mask) == 9223372036854775811 && (value ^ mask) == 9223372036854775811 &&
        (narrow << count) == 0 && (narrow & narrowMask) == 0 &&
        (narrow | narrowMask) == 131 && (narrow ^ narrowMask) == 131
}

main(): Int64 {
    if (foo() != -6 || !checkSigned() || !checkUnsigned()) {
        println("integer bitwise folding produced an incorrect result")
        return 1
    }
    return 0
}
