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
// ASSERT: scan Constant(-1i)
// ASSERT: scan-not RShift(

// Issue #1388: an unsigned shift count must not turn arithmetic right shift into logical right shift.
func foo(): Int64 {
    let negative: Int64 = -2
    let one: UInt64 = 1
    return negative >> one
}

func checkSignedWidths(): Bool {
    let i8: Int8 = -3
    let i16: Int16 = -3
    let i32: Int32 = -3
    let i64: Int64 = -3
    let native: IntNative = -3
    let zero: UInt8 = 0
    let one: UInt64 = 1
    let signedOne: Int8 = 1
    let positive: Int64 = 6
    return (i8 >> one) == -2 && (i16 >> one) == -2 && (i32 >> one) == -2 &&
        (i64 >> one) == -2 && (native >> one) == -2 && (i64 >> signedOne) == -2 &&
        (i8 >> 7u8) == -1 && (i16 >> 15u16) == -1 && (i32 >> 31u32) == -1 &&
        (i64 >> 63u64) == -1 && (i64 >> zero) == -3 && (positive >> one) == 3
}

func checkUnsignedWidths(): Bool {
    let u8: UInt8 = 128
    let u16: UInt16 = 32768
    let u32: UInt32 = 2147483648
    let u64: UInt64 = 9223372036854775808
    let native: UIntNative = 8
    let maximum: UInt64 = 18446744073709551615
    let zero: UInt8 = 0
    let one: Int8 = 1
    let unsignedOne: UInt64 = 1
    return (u8 >> one) == 64 && (u16 >> one) == 16384 && (u32 >> one) == 1073741824 &&
        (u64 >> one) == 4611686018427387904 && (native >> one) == 4 &&
        (u64 >> unsignedOne) == 4611686018427387904 && (maximum >> unsignedOne) == 9223372036854775807 &&
        (u8 >> 7u8) == 1 && (u16 >> 15u16) == 1 && (u32 >> 31u32) == 1 &&
        (u64 >> 63u64) == 1 && (u64 >> zero) == 9223372036854775808
}

main(): Int64 {
    if (foo() != -1 || !checkSignedWidths() || !checkUnsignedWidths()) {
        println("right shift did not preserve the left operand's signedness and width")
        return 1
    }
    return 0
}
