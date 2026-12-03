/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan finP=1
// ASSERT: scan finV=0
// ASSERT: scan a[0].v=42
// ASSERT: scan v.v=123

// gc-issue-1390-localq-array-gc-keepalive: GC keeps a @~local element referenced from an @local? Array alive
// Intent: Storing a @~local CV instance into an Array<CV> @ local? must root it: after the original variable is reassigned and a heavy GC collects the CP witness instance, the array slot must still be alive and un-finalized. An array element collected by GC (finV counting the CV finalizer, a[0].v reading the post-finalizer 114514) turns this case red.
// Steps:
//   1. Declare: class CV with a finalizer bumping finV and writing v = 114514; class CP with a finalizer bumping finP as the GC witness.
//   2. Trigger: let a: Array<CV> @ local? = [v] with v = CV(42); reassign v = CV(123); allocate CP(99); run gc(heavy: true); wait up to 8 seconds for finP == 1; print finP, finV, a[0].v, v.v.
//   3. Assert: run prints finP=1, finV=0, a[0].v=42, v.v=123; finV=1 or a[0].v=114514 means the array-rooted instance was collected.

import std.time.*
import std.runtime.*

var finV: Int64 = 0
var finP: Int64 = 0

// the CV finalizer writes v so the post-finalizer state is observable
class CV { var v: Int64 = 0; init(x: Int64) { v = x }; ~init() { finV += 1; v = 114514 } }
class CP { var v: Int64 = 0; init(x: Int64) { v = x }; ~init() { finP += 1 } }

main(): Int64 {
    var v = CV(42)
    // store the @~local instance into an @local? Array
    let a: Array<CV> @ local? = [v]
    // drop the v root; a[0] is now the only reference to CV(42)
    v = CV(123)
    // witness instance: finP=1 proves GC ran
    let _ = CP(99)

    // trigger GC
    gc(heavy: true)

    // wait up to 8 seconds for finP == 1
    let timeout = DateTime.now() + Duration.second * 8
    while (finP == 0 && DateTime.now() < timeout) { sleep(Duration.millisecond * 50) }

    println("finP=${finP}")
    println("finV=${finV}")
    println("a[0].v=${a[0].v}")
    println("v.v=${v.v}")
    0
}
