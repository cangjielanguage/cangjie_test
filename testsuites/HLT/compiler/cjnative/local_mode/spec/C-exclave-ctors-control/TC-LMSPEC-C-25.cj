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
// ASSERT: scan PASS-C25-A
// ASSERT: scan PASS-C25-B
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-25: throw of a ~local exception is legal, works as an if-arm value via Nothing, and crosses the exclave boundary to the caller's catch
// Intent: Pin that throw e with e of ~local mode is the legal face, that a throw occupying one arm of an if expression is legal because control-transfer expressions have Nothing type, and that the exception propagates out of the exclave to a caller-side catch; the arm rejected or the propagation broken turns the case red.
// Steps:
//   1. Declare: MyEx <: Exception with a ~local ctor, thrower(b: Bool, sink: K2 @local!): Int64 @local! whose exclave is an if with a value arm x and a throw arm; assertion by the value path and a try-catch on the throw path.
//   2. Trigger: thrower(true, s) expecting 5; thrower(false, s) under try-catch.
//   3. Assert: scan PASS-C25-A and PASS-C25-B; scan-not FAIL — v==5 and the MyEx catch fires.

class K2 {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

class MyEx <: Exception {
    init(this @ ~local) { super("myex-c25") }
}

func thrower(b: Bool, sink: K2 @local!): Int64 @local! {
    exclave {
        if (b) {
            let x: Int64 @local! = 5
            x
        } else {
            throw MyEx()
        }
    }
}

main(): Int64 {
    let s: K2 @local! = K2(1) @ local!
    let v: Int64 @local! = thrower(true, s)
    if (v == 5) {
        println("PASS-C25-A")
    } else {
        println("FAIL-C25-A v=${v}")
        return 1
    }
    try {
        let w: Int64 @local! = thrower(false, s)
        println("FAIL-C25-B no-throw v=${w}")
        return 1
    } catch (e: MyEx) {
        println("PASS-C25-B")
        return 0
    }
}
