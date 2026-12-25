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

// TC-EXT-503: for an ordinary overloaded subscript whose index parameter
// takes Extern<RT>, c[i] += v evaluates i ONCE and converts the shared value
// once per accessor -- getter and setter see the same payload
// Spec: TP 3.6 "evaluate i once before converting the whole value separately
//   for each getter or setter"; ARCH 4.3.3; s_matrix S-055 (the seat-2
//   control shape).
// Intent: Pins three counters/traces via @Expect: next() counts 1,
//   toExtern counts 2, and the Box getter/setter log the SAME payload
//   (trace "get1;set1;"). Failure signal: idx:2 or a payload mismatch (the
//   seat-2 regression dimension) fails the runner via @Expect.
// Steps:
//   1. Declare: a counting runtime ShRT, a C with overloaded get/set
//      subscripts taking Extern indices, and a counting next().
//   2. Trigger: c[next()] += 5.
//   3. Assert: @Expect compares the index counter (1), the conversion
//      counter (2), and the whole get/set trace string for equality.

import std.unittest.*
import std.unittest.testmacro.*

var gIdx: Int64 = 0
var gConvs: Int64 = 0
var gTrace: String = ""

class ShRT <: ForeignRuntime<ShRT> {
    public static func memberAccess(e: Extern<ShRT>, field: String): Extern<ShRT> { Extern<ShRT>(0) }
    public static func indexedAccess(e: Extern<ShRT>, i: Any): Extern<ShRT> { Extern<ShRT>(0) }
    public static func memberUpdate(e: Extern<ShRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<ShRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<ShRT>, args: Array<Any>): Extern<ShRT> { Extern<ShRT>(0) }
    public static func fromExtern<R>(h: Extern<ShRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<ShRT> {
        gConvs += 1
        Extern<ShRT>(v)
    }
}

class C {
    operator func [](i: Extern<ShRT>): Int64 {
        let k = ShRT.fromExtern<Int64>(i)
        gTrace += "get${k};"
        k
    }
    operator func [](i: Extern<ShRT>, value!: Int64): Unit {
        let k = ShRT.fromExtern<Int64>(i)
        gTrace += "set${k};"
    }
}

func next(): Int64 {
    gIdx += 1
    gIdx
}

@Test
public class SharedIndexTest {
    @TestCase
    func indexEvaluatedOncePayloadShared(): Unit {
        let c = C()
        c[next()] += 5
        @Expect(gIdx, 1)
        @Expect(gConvs, 2)
        @Expect(gTrace, "get1;set1;")
    }
}
