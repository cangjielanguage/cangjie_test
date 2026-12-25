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

// TC-EXT-034: multi-level pipelines whose stages are dynamic member chains
// lower left-associatively -- each stage resolves its chain segments then
// calls functionCall with the previous stage's result as the sole argument
// Spec: TP 3.5 pipeline row ("v |> e.f: evaluate v, then resolve e or e.f
//   and call it with v"); TP 3.7 order row; ARCH 4.1.3 pipeline note.
// Intent: Pins both pipelines as full-trace string equality via @Expect: a
//   |> b.x.x |> c.z.z.z |> d.q.q.q.q traces
//   "pipe3:ma x;ma x;fc;ma z;ma z;ma z;fc;ma q;ma q;ma q;ma q;fc;" and the
//   two-level form traces "pipe2:ma x;fc;ma z;fc;" -- chain segments of each
//   stage in order, each closed by one functionCall. Failure signal: a
//   reordered/interleaved stage or a missing stage call fails the runner via
//   @Expect.
// Steps:
//   1. Declare: a logging runtime PRT whose memberAccess/functionCall append
//      markers; receivers a/b/c/d.
//   2. Trigger: the three-level pipeline, then the two-level pipeline, with
//      the trace reset before each.
//   3. Assert: @Expect compares each whole trace string for equality.

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""

class PRT <: ForeignRuntime<PRT> {
    public static func memberAccess(e: Extern<PRT>, field: String): Extern<PRT> {
        gTrace += "ma " + field + ";"
        Extern<PRT>(0)
    }
    public static func indexedAccess(e: Extern<PRT>, i: Any): Extern<PRT> { Extern<PRT>(0) }
    public static func memberUpdate(e: Extern<PRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<PRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<PRT>, args: Array<Any>): Extern<PRT> {
        gTrace += "fc;"
        Extern<PRT>(0)
    }
    public static func fromExtern<R>(h: Extern<PRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<PRT> { Extern<PRT>(v) }
}

@Test
public class PipelineLoweringTest {
    @TestCase
    func multiStageChainsLowerLeftAssociatively(): Unit {
        let a = PRT.toExtern<Int64>(0)
        let b = PRT.toExtern<Int64>(0)
        let c = PRT.toExtern<Int64>(0)
        let d = PRT.toExtern<Int64>(0)

        gTrace = "pipe3:"
        let r3 = a |> b.x.x |> c.z.z.z |> d.q.q.q.q
        let _ = r3
        @Expect(gTrace, "pipe3:ma x;ma x;fc;ma z;ma z;ma z;fc;ma q;ma q;ma q;ma q;fc;")

        gTrace = "pipe2:"
        let r2 = a |> b.x |> c.z
        let _ = r2
        @Expect(gTrace, "pipe2:ma x;fc;ma z;fc;")
    }
}
