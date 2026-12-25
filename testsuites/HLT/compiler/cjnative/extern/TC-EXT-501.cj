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

// TC-EXT-501: each of the eleven compound operators on a dynamic member
// traces read -> operator call -> write with the operator name WITHOUT the
// trailing '='
// Spec: TP 3.6 operator list; ARCH 3.2.3 "using the operator name without
//   =".
// Intent: Pins all eleven expansions as ONE full-trace string equality via
//   @Expect: e.f op= 1 for the eleven operators produces the concatenated
//   five-segment-per-op trace "compound:ma f;ma +;fc;mu f;ma f;ma -;fc;mu
//   f;ma f;ma *;fc;mu f;ma f;ma /;fc;mu f;ma f;ma %;fc;mu f;ma f;ma **;fc;
//   mu f;ma f;ma <<;fc;mu f;ma f;ma >>;fc;mu f;ma f;ma &;fc;mu f;ma f;ma
//   |;fc;mu f;ma f;ma ^;fc;mu f;" -- field read, operator member name
//   without '=', call, field write, per operator in source order. Failure
//   signal: a missing stage, a wrong operator member name, a stray '=', or
//   any reorder fails the runner via @Expect.
// Steps:
//   1. Declare: a logging runtime OpRT whose memberAccess/functionCall/
//      memberUpdate append markers.
//   2. Trigger: e.f += 1, -=, *=, /=, %=, **=, <<=, >>=, &=, |=, ^= in
//      order.
//   3. Assert: @Expect compares the whole concatenated trace string for
//      equality.

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""

class OpRT <: ForeignRuntime<OpRT> {
    public static func memberAccess(e: Extern<OpRT>, field: String): Extern<OpRT> {
        gTrace += "ma " + field + ";"
        Extern<OpRT>(1)
    }
    public static func indexedAccess(e: Extern<OpRT>, i: Any): Extern<OpRT> { Extern<OpRT>(1) }
    public static func memberUpdate(e: Extern<OpRT>, f: String, v: Any): Unit {
        gTrace += "mu " + f + ";"
    }
    public static func indexedUpdate(e: Extern<OpRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<OpRT>, args: Array<Any>): Extern<OpRT> {
        gTrace += "fc;"
        Extern<OpRT>(2)
    }
    public static func fromExtern<R>(h: Extern<OpRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<OpRT> { Extern<OpRT>(v) }
}

@Test
public class CompoundOperatorsTest {
    @TestCase
    func elevenOperatorsTraceReadCallWrite(): Unit {
        let e = OpRT.toExtern<Int64>(0)
        gTrace = "compound:"
        e.f += 1
        e.f -= 1
        e.f *= 1
        e.f /= 1
        e.f %= 1
        e.f **= 1
        e.f <<= 1
        e.f >>= 1
        e.f &= 1
        e.f |= 1
        e.f ^= 1
        @Expect(gTrace, "compound:ma f;ma +;fc;mu f;ma f;ma -;fc;mu f;ma f;ma *;fc;mu f;ma f;ma /;fc;mu f;ma f;ma %;fc;mu f;ma f;ma **;fc;mu f;ma f;ma <<;fc;mu f;ma f;ma >>;fc;mu f;ma f;ma &;fc;mu f;ma f;ma |;fc;mu f;ma f;ma ^;fc;mu f;")
    }
}
