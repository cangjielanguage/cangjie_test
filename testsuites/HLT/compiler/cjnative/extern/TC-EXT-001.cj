/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %output %run_utest_opt %run_args 2>&1

// TC-EXT-001: the four basic dynamic operation shapes lower to the exact
// ForeignRuntime call sequence the desugaring table promises
// Spec: ARCH 3.2.2 DESUGAR table (e.f/e[i]/e(a,b)/updates); TP 3.5 rows 1-4.
// Intent: Pins the lowering sequence as a full-trace string equality: e.f,
//   e[0], e(1,2), e.f = 9, e[0] = "a" produce exactly the trace
//   "memberAccess f;indexedAccess;functionCall;memberUpdate f;indexedUpdate;"
//   -- order, spelling, and call count pinned byte-exact by @Expect; the
//   unittest runner exits non-zero on any mismatch, which fails the case.
//   Failure signal: a missing, extra, reordered, or respelled runtime call
//   turns this case red via the runner exit code.
// Steps:
//   1. Declare: a logging runtime LogRT whose seven functions append markers
//      to a global trace; receiver e with payload 0.
//   2. Trigger: one statement per shape, in the order above.
//   3. Assert: @Expect compares the whole trace string for equality (the
//      update values pass through unconverted).

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""

class LogRT <: ForeignRuntime<LogRT> {
    public static func memberAccess(e: Extern<LogRT>, field: String): Extern<LogRT> {
        gTrace = gTrace + "memberAccess " + field + ";"
        Extern<LogRT>(41)
    }
    public static func indexedAccess(e: Extern<LogRT>, i: Any): Extern<LogRT> {
        gTrace = gTrace + "indexedAccess;"
        Extern<LogRT>(0)
    }
    public static func memberUpdate(e: Extern<LogRT>, f: String, v: Any): Unit {
        gTrace = gTrace + "memberUpdate " + f + ";"
    }
    public static func indexedUpdate(e: Extern<LogRT>, i: Any, v: Any): Unit {
        gTrace = gTrace + "indexedUpdate;"
    }
    public static func functionCall(e: Extern<LogRT>, args: Array<Any>): Extern<LogRT> {
        gTrace = gTrace + "functionCall;"
        Extern<LogRT>(args.size)
    }
    public static func fromExtern<R>(h: Extern<LogRT>): R {
        (Extern.getPayload(h) as R).getOrThrow()
    }
    public static func toExtern<R>(v: R): Extern<LogRT> {
        Extern<LogRT>(v)
    }
}

@Test
public class DesugarTraceTest {
    @TestCase
    func basicShapesExactSequence(): Unit {
        gTrace = ""
        let e = LogRT.toExtern<Int64>(0)
        let _ = e.f
        let _ = e[0]
        let _ = e(1, 2)
        e.f = 9
        e[0] = "a"
        @Expect(gTrace, "memberAccess f;indexedAccess;functionCall;memberUpdate f;indexedUpdate;")
    }
}
