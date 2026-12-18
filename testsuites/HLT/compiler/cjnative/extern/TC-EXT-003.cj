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

// TC-EXT-003: the three compound-assignment desugaring branches expand with
// the receiver and index evaluated exactly once
// Spec: ARCH 3.2.3 compound assignment (three branches); ARCH 4.3.3 "i' is
//   mapped to i / i is shared"; lang-spec-4 (compound assignment): "a is
//   evaluated only once (its side effects occur only once)".
// Intent: Pins each branch as full-trace string equality via @Expect: (a)
//   extern variable v += 1 traces the operator read+call WITHOUT a
//   memberUpdate; (b) dynamic member e.f += 5 traces read->op->update; (c)
//   dynamic index e[i] += 5 traces access->op->update with e and i each
//   evaluated once; (d) getHolder().x *= 2 evaluates the receiver exactly
//   once. Failure signal: a doubled receiver/index counter, a stray
//   memberUpdate on the variable branch, or any reordered/missing segment
//   fails the runner via @Expect.
// Steps:
//   1. Declare: a logging runtime LogRT whose functions append markers to a
//      global trace; a Holder with an Extern field behind getHolder().
//   2. Trigger: v += 1, then e.f += 5, then e[i] += 5, then
//      getHolder().x *= 2, resetting the trace before each.
//   3. Assert: @Expect compares each whole trace string for equality and the
//      holder visit counter for 1.

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""
var gHolderVisits: Int64 = 0

class LogRT <: ForeignRuntime<LogRT> {
    public static func memberAccess(e: Extern<LogRT>, field: String): Extern<LogRT> {
        gTrace = gTrace + "memberAccess " + field + ";"
        if (field == "+") { Extern<LogRT>(41) } else { Extern<LogRT>(0) }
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
        gTrace = gTrace + "functionCall +;"
        Extern<LogRT>((Extern.getPayload(e) as Int64).getOrThrow() + (args[0] as Int64).getOrThrow())
    }
    public static func fromExtern<R>(h: Extern<LogRT>): R {
        (Extern.getPayload(h) as R).getOrThrow()
    }
    public static func toExtern<R>(v: R): Extern<LogRT> {
        Extern<LogRT>(v)
    }
}

class Holder {
    var x: Extern<LogRT> = LogRT.toExtern<Int64>(40)
}

var gHolder: Holder = Holder()

func getHolder(): Holder {
    gHolderVisits += 1
    gHolder
}

@Test
public class CompoundDesugarTest {
    @TestCase
    func threeBranchesSingleEval(): Unit {
        var v = LogRT.toExtern<Int64>(0)
        gTrace = "compound:"
        v += 1
        @Expect(gTrace, "compound:memberAccess +;functionCall +;")
        let e = LogRT.toExtern<Int64>(0)
        gTrace = "compound:"
        e.f += 5
        @Expect(gTrace, "compound:memberAccess f;memberAccess +;functionCall +;memberUpdate f;")
        let i = 0
        gTrace = "compound:"
        e[i] += 5
        @Expect(gTrace, "compound:indexedAccess;memberAccess +;functionCall +;indexedUpdate;")
        gHolderVisits = 0
        getHolder().x *= 2
        @Expect(gHolderVisits, 1)
    }
}
