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

// TC-EXT-101: nested dynamic chains lower one memberAccess/indexedAccess
// per segment, innermost receiver first
// Spec: ARCH 3.2.2 examples 1/4 (e1.x.y, e1.a[e2.b]); TP 3.5 rows 1-2.
// Intent: Pins three chain shapes as full-trace string equality via @Expect:
//   e.f.g.h traces "chain1:ma f;ma g;ma h;", e.a[0].b traces
//   "chain2:ma a;ia;ma b;", and e.f[0] traces "chain3:ma f;ia;" -- one
//   marker per segment in source order. Failure signal: a reordered or
//   missing segment marker fails the runner via @Expect.
// Steps:
//   1. Declare: a logging runtime LogRT whose memberAccess/indexedAccess
//      append markers.
//   2. Trigger: e.f.g.h; then e.a[0].b; then e.f[0], with the trace reset
//      before each.
//   3. Assert: @Expect compares each whole trace string for equality.

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""

class LogRT <: ForeignRuntime<LogRT> {
    public static func memberAccess(e: Extern<LogRT>, field: String): Extern<LogRT> {
        gTrace += "ma " + field + ";"
        Extern<LogRT>(0)
    }
    public static func indexedAccess(e: Extern<LogRT>, i: Any): Extern<LogRT> {
        gTrace += "ia;"
        Extern<LogRT>(0)
    }
    public static func memberUpdate(e: Extern<LogRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<LogRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<LogRT>, args: Array<Any>): Extern<LogRT> { Extern<LogRT>(0) }
    public static func fromExtern<R>(h: Extern<LogRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<LogRT> { Extern<LogRT>(v) }
}

@Test
public class ChainLoweringTest {
    @TestCase
    func nestedChainsSegmentBySegment(): Unit {
        let e = LogRT.toExtern<Int64>(0)
        gTrace = "chain1:"
        let _ = e.f.g.h
        @Expect(gTrace, "chain1:ma f;ma g;ma h;")

        gTrace = "chain2:"
        let _ = e.a[0].b
        @Expect(gTrace, "chain2:ma a;ia;ma b;")

        gTrace = "chain3:"
        let _ = e.f[0]
        @Expect(gTrace, "chain3:ma f;ia;")
    }
}
