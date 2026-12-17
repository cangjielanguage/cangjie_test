// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: coverage_compare_kinds.c
// EXEC: %clang -std=c11 -c coverage_compare_kinds.c -o hook.o
// EXEC: %compiler -O0 --sanitizer-coverage-trace-compares %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK: runtime and constant comparisons
*/
// EXEC: %compiler -O2 --sanitizer-coverage-trace-compares %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK: runtime and constant comparisons
*/
// EXEC: %compiler -O2 -g --sanitizer-coverage-trace-compares %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK: runtime and constant comparisons
*/

foreign func comparisonInput8(which: UInt64): UInt8
foreign func comparisonInput16(which: UInt64): UInt16
foreign func comparisonInput32(which: UInt64): UInt32
foreign func comparisonInput64(which: UInt64): UInt64
foreign func comparisonSignedInput(which: UInt64): Int8
foreign func beginComparison(which: UInt64): Unit
foreign func checkComparison(result: Bool): Unit
foreign func finishComparisons(): Int64

main(): Int64 {
    unsafe {
        let a8 = comparisonInput8(0)
        let b8 = comparisonInput8(1)
        beginComparison(0)
        checkComparison(a8 < b8)
        beginComparison(1)
        checkComparison(a8 < 7u8)
        beginComparison(2)
        checkComparison(7u8 < a8)

        let a16 = comparisonInput16(0)
        let b16 = comparisonInput16(1)
        beginComparison(3)
        checkComparison(a16 < b16)
        beginComparison(4)
        checkComparison(a16 < 7u16)
        beginComparison(5)
        checkComparison(7u16 < a16)

        let a32 = comparisonInput32(0)
        let b32 = comparisonInput32(1)
        beginComparison(6)
        checkComparison(a32 < b32)
        beginComparison(7)
        checkComparison(a32 < 7u32)
        beginComparison(8)
        checkComparison(7u32 < a32)

        let a64 = comparisonInput64(0)
        let b64 = comparisonInput64(1)
        beginComparison(9)
        checkComparison(a64 < b64)
        beginComparison(10)
        checkComparison(a64 < 7u64)
        beginComparison(11)
        checkComparison(7u64 < a64)

        let signedA = comparisonSignedInput(0)
        let signedB = comparisonSignedInput(1)
        beginComparison(12)
        checkComparison(signedA < signedB)
        beginComparison(13)
        checkComparison(signedA < -1i8)
        beginComparison(14)
        checkComparison(-1i8 < signedA)

        let first = spawn { => UInt64(10) }
        let second = spawn { => UInt64(20) }
        let x = first.get()
        let y = second.get()
        beginComparison(15)
        checkComparison(x < y)
        finishComparisons()
    }
}
