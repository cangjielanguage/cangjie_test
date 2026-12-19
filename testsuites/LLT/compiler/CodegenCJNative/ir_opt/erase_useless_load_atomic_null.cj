// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A discarded atomic load must really load. On a null reference the load faults,
// so the statement after it is never reached. Without the atomic load the
// dereference is removed together with the load and the program continues.
// https://gitcode.com/Cangjie/cangjie_compiler/issues/1731

// TIMEOUT: 30
// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output %run_args 2>&1 | compare %f

// ASSERT: scan before-load
// ASSERT: scan-not after-load

import std.sync.*
import std.env.*

main(args: Array<String>) {
    // A null reference that cjc can see makes it ICE, so it is hidden behind a
    // run-time condition: with no command-line argument it stays null.
    var a: AtomicInt64 = unsafe { zeroValue<AtomicInt64>() }
    if (args.size > 0) {
        a = AtomicInt64(42)
    }
    println("before-load")
    getStdOut().flush()
    a.load()
    println("after-load")
}
