// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Keep cross-package calls so each package must use its own coverage buffer.
// DEPENDENCE: coverage_globals.c coverage_global_a.cj.in coverage_global_b.cj.in
// EXEC: %clang -std=c11 -c coverage_globals.c -o hook.o
// EXEC: cp coverage_global_a.cj.in library_a.cj
// EXEC: cp coverage_global_b.cj.in library_b.cj
// EXEC: %compiler -O0 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --output-type=staticlib library_a.cj -o libcoverage_a.a
// EXEC: %compiler -O0 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --output-type=staticlib library_b.cj -o libcoverage_b.a
// EXEC: %compiler -O0 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --import-path . -L . -lcoverage_a -lcoverage_b %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK: counter buffers=3
*/
// EXEC: %compiler -O2 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --output-type=staticlib library_a.cj -o libcoverage_a.a
// EXEC: %compiler -O2 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --output-type=staticlib library_b.cj -o libcoverage_b.a
// EXEC: %compiler -O2 --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --import-path . -L . -lcoverage_a -lcoverage_b %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK: counter buffers=3
*/
// EXEC: %compiler -O2 -g --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --output-type=staticlib library_a.cj -o libcoverage_a.a
// EXEC: %compiler -O2 -g --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --output-type=staticlib library_b.cj -o libcoverage_b.a
// EXEC: %compiler -O2 -g --fno-chir-function-inlining --sanitizer-coverage-inline-8bit-counters --import-path . -L . -lcoverage_a -lcoverage_b %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK: counter buffers=3
*/

import coverage_a.*
import coverage_b.*

foreign func finishCoverageGlobals(value: Int64): Int64

main(): Int64 {
    let value = fromA(10) + fromB(10)
    unsafe { finishCoverageGlobals(value) }
}
