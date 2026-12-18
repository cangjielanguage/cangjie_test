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

// TC-EXT-004: operand evaluation precedes runtime calls in every dynamic
// form, and a throwing runtime call skips every later operand and call
// Spec: TP 3.7 evaluation-order table + "when a runtime function throws,
//   subsequent operands and runtime calls are skipped; finally still
//   applies"; ARCH 3.2.2 "standard Cangjie evaluation order".
// Intent: Pins five order sequences as full-trace string equality via
//   @Expect (index update, member call, member compound, pipeline, exception
//   short-circuit) with side-effecting operand functions: a throwing runtime
//   call leaves later operands and calls untraced while the finally block
//   still runs. Failure signal: any reordered operand or runtime call, or a
//   missed skip, fails the runner via @Expect.
// Steps:
//   1. Declare: a logging runtime LogRT (memberAccess "boom" throws) and
//      side-effecting operand functions f1/f2/f3/fe/fThrow/i0/v1/v2 that
//      append markers.
//   2. Trigger: f1()[f2()] = f3(); f1().m(f2(), f3()); f1().m += f2();
//      f1() |> fe().m; then gSlot[fThrow()] = f3() inside try/catch/finally.
//   3. Assert: @Expect compares each whole trace string for equality
//      (ord1..ord5).

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""

class LogRT <: ForeignRuntime<LogRT> {
    public static func memberAccess(e: Extern<LogRT>, field: String): Extern<LogRT> {
        gTrace = gTrace + "memberAccess " + field + ";"
        if (field == "boom") { throw ExternMemberAccessException("boom") }
        Extern<LogRT>(0)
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
        Extern<LogRT>(0)
    }
    public static func fromExtern<R>(h: Extern<LogRT>): R {
        (Extern.getPayload(h) as R).getOrThrow()
    }
    public static func toExtern<R>(v: R): Extern<LogRT> {
        Extern<LogRT>(v)
    }
}

var gSlot: Extern<LogRT> = LogRT.toExtern<Int64>(0)
var gVal: Extern<LogRT> = LogRT.toExtern<Int64>(0)

func f1(): Extern<LogRT> {
    gTrace = gTrace + "f1;"
    gSlot
}
func f2(): Int64 {
    gTrace = gTrace + "f2;"
    0
}
func fe(): Extern<LogRT> {
    gTrace = gTrace + "fe;"
    gVal
}
func fThrow(): Int64 {
    gTrace = gTrace + "f2;"
    throw ExternMemberAccessException("f2 throws")
}
func f3(): Int64 {
    gTrace = gTrace + "f3;"
    0
}
func i0(): Int64 {
    gTrace = gTrace + "i0;"
    0
}
func v1(): Int64 {
    gTrace = gTrace + "v1;"
    1
}
func v2(): Int64 {
    gTrace = gTrace + "v2;"
    2
}

@Test
public class EvaluationOrderTest {
    @TestCase
    func operandsBeforeCallsAndThrowSkip(): Unit {
        gTrace = "ord1:"
        f1()[f2()] = f3()
        @Expect(gTrace, "ord1:f1;f2;f3;indexedUpdate;")

        gTrace = "ord2:"
        let _ = f1().m(f2(), f3())
        @Expect(gTrace, "ord2:f1;memberAccess m;f2;f3;functionCall;")

        gTrace = "ord3:"
        f1().m += f2()
        @Expect(gTrace, "ord3:f1;memberAccess m;memberAccess +;f2;functionCall;memberUpdate m;")

        gTrace = "ord4:"
        let _ = f1() |> fe().m
        @Expect(gTrace, "ord4:f1;fe;memberAccess m;functionCall;")

        gTrace = "ord5:"
        try {
            gSlot[fThrow()] = f3()
            gTrace = gTrace + "unreachable;"
        } catch (_: Exception) {
            gTrace = gTrace + "skip-rest;"
        } finally {
            gTrace = gTrace + "finally-ran;"
        }
        @Expect(gTrace, "ord5:f2;skip-rest;finally-ran;")
    }
}
