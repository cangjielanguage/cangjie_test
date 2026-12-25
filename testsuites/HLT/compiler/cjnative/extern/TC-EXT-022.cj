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

// TC-EXT-022: member calls with arguments, chained calls, trailing-lambda
// arguments, and lambda-body laziness -- arguments arrive in source order as
// Array<Any>, and a lambda body's dynamic operations run only when the
// lambda is CALLED
// Spec: TP 3.5 rows (call forms, "a trailing lambda is an argument", "The
//   operations in the lambda body run only when the lambda is called");
//   s_matrix S-036/X-041.
// Intent: Pins four facts as full-trace string equality via @Expect: (a)
//   e.f(1, 2) traces "call1:ma f;fc;"; (b) e.f(1)(2) traces
//   "call2:ma f;fc;fc;"; (c) the trailing-lambda form e.f { => 1 } traces
//   "call3:ma f;fc;"; (d) laziness -- right after the lambda value is
//   created the trace is still "lazy:" and only after the explicit invoke
//   does it grow to "lazy:ma f;". Failure signal: eager lambda evaluation,
//   a missing call, or any reordered segment fails the runner via @Expect.
// Steps:
//   1. Declare: a logging runtime CLRT whose memberAccess/functionCall
//      append markers.
//   2. Trigger: e.f(1, 2); e.f(1)(2); e.f { => 1 }; then create { =>
//      e.f }, assert the trace unchanged, invoke it, assert the growth.
//   3. Assert: @Expect compares each whole trace string for equality at
//      each step.

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""

class CLRT <: ForeignRuntime<CLRT> {
    public static func memberAccess(e: Extern<CLRT>, field: String): Extern<CLRT> {
        gTrace += "ma " + field + ";"
        Extern<CLRT>(0)
    }
    public static func indexedAccess(e: Extern<CLRT>, i: Any): Extern<CLRT> { Extern<CLRT>(0) }
    public static func memberUpdate(e: Extern<CLRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<CLRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<CLRT>, args: Array<Any>): Extern<CLRT> {
        gTrace += "fc;"
        Extern<CLRT>(0)
    }
    public static func fromExtern<R>(h: Extern<CLRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<CLRT> { Extern<CLRT>(v) }
}

@Test
public class CallFormsTest {
    @TestCase
    func memberCallsTrailingLambdaAndLaziness(): Unit {
        let e = CLRT.toExtern<Int64>(0)
        gTrace = "call1:"
        let _ = e.f(1, 2)
        @Expect(gTrace, "call1:ma f;fc;")

        gTrace = "call2:"
        let _ = e.f(1)(2)
        @Expect(gTrace, "call2:ma f;fc;fc;")

        gTrace = "call3:"
        let _ = e.f { => 1 }
        @Expect(gTrace, "call3:ma f;fc;")

        gTrace = "lazy:"
        let lam = { => e.f }
        @Expect(gTrace, "lazy:")
        let _ = lam()
        @Expect(gTrace, "lazy:ma f;")
    }
}
