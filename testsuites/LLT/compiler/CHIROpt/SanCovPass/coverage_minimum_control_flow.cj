// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Compare slot counts with and without trace-memcmp; do not bind tests to min IR.
// DEPENDENCE: coverage_minimum_control_flow.c verify_coverage_counts.py
// EXEC: %clang -std=c11 -c coverage_minimum_control_flow.c -o hook.o
// EXEC: %compiler -O0 --fno-chir-function-inlining --sanitizer-coverage-trace-pc-guard %f hook.o -o baseline.out
// EXEC: %run %run_opt baseline.out %run_args > baseline.txt
// EXEC: %compiler -O0 --fno-chir-function-inlining --sanitizer-coverage-trace-pc-guard --sanitizer-coverage-trace-memcmp %f hook.o -o traced.out
// EXEC: %run %run_opt traced.out %run_args > traced.txt
// EXEC: %python verify_coverage_counts.py baseline.txt traced.txt
// EXEC: %compiler -O0 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters %f hook.o -o baseline.out
// EXEC: %run %run_opt baseline.out %run_args > baseline.txt
// EXEC: %compiler -O0 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --sanitizer-coverage-trace-memcmp %f hook.o -o traced.out
// EXEC: %run %run_opt traced.out %run_args > traced.txt
// EXEC: %python verify_coverage_counts.py baseline.txt traced.txt
// EXEC: %compiler -O2 --fno-chir-function-inlining --sanitizer-coverage-trace-pc-guard %f hook.o -o baseline.out
// EXEC: %run %run_opt baseline.out %run_args > baseline.txt
// EXEC: %compiler -O2 --fno-chir-function-inlining --sanitizer-coverage-trace-pc-guard --sanitizer-coverage-trace-memcmp %f hook.o -o traced.out
// EXEC: %run %run_opt traced.out %run_args > traced.txt
// EXEC: %python verify_coverage_counts.py baseline.txt traced.txt
// EXEC: %compiler -O2 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters %f hook.o -o baseline.out
// EXEC: %run %run_opt baseline.out %run_args > baseline.txt
// EXEC: %compiler -O2 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --sanitizer-coverage-trace-memcmp %f hook.o -o traced.out
// EXEC: %run %run_opt traced.out %run_args > traced.txt
// EXEC: %python verify_coverage_counts.py baseline.txt traced.txt
// EXEC: %compiler -O2 -g --fno-chir-function-inlining --sanitizer-coverage-trace-pc-guard %f hook.o -o baseline.out
// EXEC: %run %run_opt baseline.out %run_args > baseline.txt
// EXEC: %compiler -O2 -g --fno-chir-function-inlining --sanitizer-coverage-trace-pc-guard --sanitizer-coverage-trace-memcmp %f hook.o -o traced.out
// EXEC: %run %run_opt traced.out %run_args > traced.txt
// EXEC: %python verify_coverage_counts.py baseline.txt traced.txt
// EXEC: %compiler -O2 -g --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters %f hook.o -o baseline.out
// EXEC: %run %run_opt baseline.out %run_args > baseline.txt
// EXEC: %compiler -O2 -g --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --sanitizer-coverage-trace-memcmp %f hook.o -o traced.out
// EXEC: %run %run_opt traced.out %run_args > traced.txt
// EXEC: %python verify_coverage_counts.py baseline.txt traced.txt

foreign func expectComparisonLength(length: UInt32): Unit
foreign func finishCoverageCheck(): Int64

func arrayEqual(left: Array<Int64>, right: Array<Int64>): Bool {
    let equal = left == right
    try {
        if (equal) { throw Exception("equal") }
        return false
    } catch (_: Exception) {
        return true
    }
}

func stringEqual(left: String, right: String): Bool {
    let equal = left == right
    try {
        if (equal) { throw Exception("equal") }
        return false
    } catch (_: Exception) {
        return true
    }
}

main(): Int64 {
    let longArray = [10, 20, 30]
    let shortArray = [10]
    let emptyArray = Array<Int64>()
    unsafe { expectComparisonLength(8) }
    if (arrayEqual(longArray, shortArray)) { return 1 }
    unsafe { expectComparisonLength(8) }
    if (arrayEqual(shortArray, longArray)) { return 2 }
    unsafe { expectComparisonLength(0) }
    if (arrayEqual(longArray, emptyArray)) { return 3 }
    unsafe { expectComparisonLength(8) }
    if (!arrayEqual(shortArray, shortArray)) { return 4 }
    unsafe { expectComparisonLength(1) }
    if (stringEqual("abcd", "a")) { return 5 }
    unsafe { expectComparisonLength(1) }
    if (stringEqual("a", "abcd")) { return 6 }
    unsafe { expectComparisonLength(0) }
    if (stringEqual("abcd", "")) { return 7 }
    unsafe { expectComparisonLength(1) }
    if (!stringEqual("a", "a")) { return 8 }
    unsafe { finishCoverageCheck() }
}
