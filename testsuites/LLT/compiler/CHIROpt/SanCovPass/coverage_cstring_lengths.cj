// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: coverage_cstring_hook.c
// EXEC: %clang -c coverage_cstring_hook.c -o hook.o
// EXEC: %compiler -O0 --sanitizer-coverage-trace-memcmp %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
MEMCMP:2
true
STRNCMP:2
false
MEMCMP:2
false
STRNCMP:2
false
MEMCMP:0
true
STRNCMP:0
true
MEMCMP:8
true
STRNCMP:8
true
*/
// EXEC: %compiler -O2 --sanitizer-coverage-trace-memcmp %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
MEMCMP:2
true
STRNCMP:2
false
MEMCMP:2
false
STRNCMP:2
false
MEMCMP:0
true
STRNCMP:0
true
MEMCMP:8
true
STRNCMP:8
true
*/
// EXEC: %compiler -O2 -g --sanitizer-coverage-trace-memcmp %f hook.o -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
MEMCMP:2
true
STRNCMP:2
false
MEMCMP:2
false
STRNCMP:2
false
MEMCMP:0
true
STRNCMP:0
true
MEMCMP:8
true
STRNCMP:8
true
*/

main() {
    unsafe {
        let text = LibC.mallocCString("abcdefgh")
        let short = LibC.mallocCString("ab")
        let empty = LibC.mallocCString("")
        println(text.startsWith(short))
        println(text.endsWith(short))
        println(short.startsWith(text))
        println(short.endsWith(text))
        println(text.startsWith(empty))
        println(text.endsWith(empty))
        println(text.startsWith(text))
        println(text.endsWith(text))
        LibC.free(empty)
        LibC.free(short)
        LibC.free(text)
    }
}
