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

// TC-EXT-027: a multiple assignment evaluates BOTH right-hand values
// first, then each target and its update in order
// Spec: TP 3.7 ("(f1().a, f2()[i()]) = (v1(), v2()) evaluates both
//   right-hand values first, then each target and update in order");
//   s_matrix S-063.
// Intent: Pins the whole sequence as full-trace string equality via @Expect:
//   "(f1().a, f2()[0]) = (v1(), v2())" traces "mord:v1;v2;f1;mu a;f2;iu;" --
//   both right-hand values before any target, then target-by-target with
//   each update. Failure signal: an interleaved evaluation fails the runner
//   via @Expect.
// Steps:
//   1. Declare: a logging runtime MRT (memberUpdate/indexedUpdate markers)
//      and side-effecting functions f1/f2/v1/v2.
//   2. Trigger: (f1().a, f2()[0]) = (v1(), v2()).
//   3. Assert: @Expect compares the whole trace string for equality.

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""

class MRT <: ForeignRuntime<MRT> {
    public static func memberAccess(e: Extern<MRT>, field: String): Extern<MRT> {
        gTrace += "ma " + field + ";"
        Extern<MRT>(0)
    }
    public static func indexedAccess(e: Extern<MRT>, i: Any): Extern<MRT> { Extern<MRT>(0) }
    public static func memberUpdate(e: Extern<MRT>, f: String, v: Any): Unit {
        gTrace += "mu " + f + ";"
    }
    public static func indexedUpdate(e: Extern<MRT>, i: Any, v: Any): Unit {
        gTrace += "iu;"
    }
    public static func functionCall(e: Extern<MRT>, args: Array<Any>): Extern<MRT> { Extern<MRT>(0) }
    public static func fromExtern<R>(h: Extern<MRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<MRT> { Extern<MRT>(v) }
}

var gSlot: Extern<MRT> = MRT.toExtern<Int64>(0)

func f1(): Extern<MRT> {
    gTrace += "f1;"
    gSlot
}
func f2(): Extern<MRT> {
    gTrace += "f2;"
    gSlot
}
func v1(): Int64 {
    gTrace += "v1;"
    1
}
func v2(): Int64 {
    gTrace += "v2;"
    2
}

@Test
public class MultipleAssignOrderTest {
    @TestCase
    func rightHandValuesFirstThenTargetsInOrder(): Unit {
        gTrace = "mord:"
        (f1().a, f2()[0]) = (v1(), v2())
        @Expect(gTrace, "mord:v1;v2;f1;mu a;f2;iu;")
    }
}
