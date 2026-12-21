// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for llvm-project issue #251: cj-pea must not treat the write at
// byte offset 2^32 + 16 as the reference field at offset 16. With the bug,
// `keep` is stack-allocated and escapedBox points into the returned frame.
// DEPENDENCE: repro
// EXEC: %compiler %cmp_opt %enableO2 %compile_lib_opt repro/repro.cj -o repro.%middle
// EXEC: %compiler %cmp_opt %enableO2 %f repro.%middle -o %output
// (not Windows) RUN-EXEC: %run env cjHeapSize=8gb %run_opt %output %run_args
// (Windows) RUN-EXEC: set "cjHeapSize=8gb" && %run %run_opt %output %run_args

import repro.*

main(args: Array<String>): Int64 {
    trigger(args)
    println("after trigger")
    var result = -1
    match (escapedBox) {
        case Some(b) => result = b.value
        case None => ()
    }
    return if (result == 42) { 0 } else { 1 }
}
