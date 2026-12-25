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

// TC-EXT-026a: the variable-compound result is Unit-bindable, a STATIC
// field compound also lowers dynamically, and c[i]++/-- with ordinary
// subscripts evaluate i once per accessor pair
// Spec: TP 3.6 ("a: Extern<T> a var variable, a field or a static field";
//   "c[i]++ and c[i]-- with ordinary overloaded subscripts"); s_matrix
//   S-053/S-055.
// Intent: Pins three facts via @Expect: (a) let u: Unit = (v += 1) converts
//   once and binds (conversion counter reaches 2 including the static-field
//   initializer); (b) the static-field compound traces the operator
//   read+call exactly ("ma +;fc;" after the "static:" prefix); (c)
//   c[next()]++ and c[next()]-- each evaluate next() exactly once (index
//   counter 2 total) and trace get/set pairs sharing payloads
//   ("get1;set1;get2;set2;"). Failure signal: a wrong conversion count, a
//   doubled index evaluation, or a missing expansion fails the runner via
//   @Expect.
// Steps:
//   1. Declare: a counting runtime IRT, a C2 with overloaded get/set
//      subscripts taking Extern indices, a static Extern field host, and a
//      counting next().
//   2. Trigger: let u: Unit = (v += 1); StaticHost.sf += 1; c[next()]++;
//      c[next()]--.
//   3. Assert: @Expect compares the conversion counter (2), the static trace
//      string, the index counter (2), and the get/set trace string.

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""
var gConvs: Int64 = 0
var gIdx: Int64 = 0

class IRT <: ForeignRuntime<IRT> {
    public static func memberAccess(e: Extern<IRT>, field: String): Extern<IRT> {
        gTrace += "ma " + field + ";"
        Extern<IRT>(1)
    }
    public static func indexedAccess(e: Extern<IRT>, i: Any): Extern<IRT> { Extern<IRT>(1) }
    public static func memberUpdate(e: Extern<IRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<IRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<IRT>, args: Array<Any>): Extern<IRT> {
        gTrace += "fc;"
        Extern<IRT>(2)
    }
    public static func fromExtern<R>(h: Extern<IRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<IRT> {
        gConvs += 1
        Extern<IRT>(v)
    }
}

class C2 {
    operator func [](i: Extern<IRT>): Int64 {
        let k = IRT.fromExtern<Int64>(i)
        gTrace += "get${k};"
        k
    }
    operator func [](i: Extern<IRT>, value!: Int64): Unit {
        let k = IRT.fromExtern<Int64>(i)
        gTrace += "set${k};"
    }
}

class StaticHost {
    static var sf: Extern<IRT> = IRT.toExtern<Int64>(1)
}

var gC: C2 = C2()

func next(): Int64 {
    gIdx += 1
    gIdx
}

@Test
public class CompoundUnitTest {
    @TestCase
    func unitBindingStaticFieldAndIncDec(): Unit {
        var v = IRT.toExtern<Int64>(0)
        let u: Unit = (v += 1)
        let _ = u
        gTrace = "static:"
        StaticHost.sf += 1
        @Expect(gConvs, 2)
        @Expect(gTrace, "static:ma +;fc;")

        gTrace = ""
        gC[next()]++
        gC[next()]--
        @Expect(gIdx, 2)
        @Expect(gTrace, "get1;set1;get2;set2;")
    }
}
