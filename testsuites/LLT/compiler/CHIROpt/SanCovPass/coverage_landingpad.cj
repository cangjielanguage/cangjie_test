// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: coverage_landingpad_hook.c
// EXEC: %clang -c coverage_landingpad_hook.c -o hook.o
// EXEC: %compiler -O0 --sanitizer-coverage-trace-pc-guard %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
CAUGHT
CAUGHT_DIRECT
instrumented=true
*/
// EXEC: %compiler -O2 --sanitizer-coverage-trace-pc-guard %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
CAUGHT
CAUGHT_DIRECT
instrumented=true
*/
// EXEC: %compiler -O2 -g --sanitizer-coverage-trace-pc-guard %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
CAUGHT
CAUGHT_DIRECT
instrumented=true
*/

foreign func guardHits(): UInt64

func thrower(x: Int64): Int64 {
    if (x == 0) { throw Exception("boom") }
    return x
}

main(args: Array<String>) {
    try {
        println(thrower(args.size))
    } catch (_: Exception) {
        println("CAUGHT")
    }
    try {
        throw Exception("direct")
    } catch (_: Exception) {
        println("CAUGHT_DIRECT")
    }
    unsafe { println("instrumented=${guardHits() > 0}") }
}
