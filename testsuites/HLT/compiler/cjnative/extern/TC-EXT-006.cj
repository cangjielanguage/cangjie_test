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

// TC-EXT-006: a cross-runtime value converts through the TARGET runtime's
// toExtern, and a nested Extern dispatches to the outer runtime until the
// inner is explicitly extracted
// Spec: ARCH 4.1.2 conversion case 1 (Extern<RT2> converted across
//   runtimes); TP 3.5 last row (nested payload dispatch).
// Intent: Pins both routes as full-trace string equality via @Expect: (a)
//   passing Extern<RT2> where Extern<RT1> is expected logs RT1.toExtern
//   exactly once (trace "cross:RT1.toExtern;"); (b) an Extern<RTA> inside an
//   Extern<RTB> payload routes the member access to RTB, the explicit
//   extraction goes through RTB.fromExtern, and the same handle then routes
//   to RTA with the payload intact (trace "cross2:RTB.memberAccess
//   name;RTB.fromExtern;RTA.memberAccess id;" and payload 5). Failure
//   signal: a wrong runtime marker, a lost payload, or a reordered segment
//   fails the runner via @Expect.
// Steps:
//   1. Declare: runtimes RT1/RT2 (conversion markers) and RTA/RTB
//      (dispatch markers), with RTB.fromExtern extracting Extern<RTA>.
//   2. Trigger: sink1(v2) with v2 of RT2; then outer.name, explicit
//      extraction, and extracted.id on a nested Extern<RTA> payload.
//   3. Assert: @Expect compares each whole trace string for equality and the
//      extracted payload for 5.

import std.unittest.*
import std.unittest.testmacro.*

var gTrace: String = ""

class RT1 <: ForeignRuntime<RT1> {
    public static func memberAccess(e: Extern<RT1>, field: String): Extern<RT1> { throw ExternMemberAccessException("unused") }
    public static func indexedAccess(e: Extern<RT1>, i: Any): Extern<RT1> { throw ExternIndexedAccessException("unused") }
    public static func memberUpdate(e: Extern<RT1>, f: String, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func indexedUpdate(e: Extern<RT1>, i: Any, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func functionCall(e: Extern<RT1>, args: Array<Any>): Extern<RT1> { throw ExternFunctionAccessException("unused") }
    public static func fromExtern<R>(h: Extern<RT1>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<RT1> {
        gTrace += "RT1.toExtern;"
        Extern<RT1>(v)
    }
}

class RT2 <: ForeignRuntime<RT2> {
    public static func memberAccess(e: Extern<RT2>, field: String): Extern<RT2> { throw ExternMemberAccessException("unused") }
    public static func indexedAccess(e: Extern<RT2>, i: Any): Extern<RT2> { throw ExternIndexedAccessException("unused") }
    public static func memberUpdate(e: Extern<RT2>, f: String, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func indexedUpdate(e: Extern<RT2>, i: Any, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func functionCall(e: Extern<RT2>, args: Array<Any>): Extern<RT2> { throw ExternFunctionAccessException("unused") }
    public static func fromExtern<R>(h: Extern<RT2>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<RT2> { Extern<RT2>(v) }
}

class RTA <: ForeignRuntime<RTA> {
    public static func memberAccess(e: Extern<RTA>, field: String): Extern<RTA> {
        gTrace += "RTA.memberAccess " + field + ";"
        Extern<RTA>(5)
    }
    public static func indexedAccess(e: Extern<RTA>, i: Any): Extern<RTA> { throw ExternIndexedAccessException("unused") }
    public static func memberUpdate(e: Extern<RTA>, f: String, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func indexedUpdate(e: Extern<RTA>, i: Any, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func functionCall(e: Extern<RTA>, args: Array<Any>): Extern<RTA> { throw ExternFunctionAccessException("unused") }
    public static func fromExtern<R>(h: Extern<RTA>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<RTA> { Extern<RTA>(v) }
}

class RTB <: ForeignRuntime<RTB> {
    public static func memberAccess(e: Extern<RTB>, field: String): Extern<RTB> {
        gTrace += "RTB.memberAccess " + field + ";"
        Extern<RTB>(Extern.getPayload(e))
    }
    public static func indexedAccess(e: Extern<RTB>, i: Any): Extern<RTB> { throw ExternIndexedAccessException("unused") }
    public static func memberUpdate(e: Extern<RTB>, f: String, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func indexedUpdate(e: Extern<RTB>, i: Any, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func functionCall(e: Extern<RTB>, args: Array<Any>): Extern<RTB> { throw ExternFunctionAccessException("unused") }
    public static func fromExtern<R>(h: Extern<RTB>): R {
        gTrace += "RTB.fromExtern;"
        match (None<R>) {
            case _: Option<Extern<RTA>> => (Extern.getPayload(h) as R).getOrThrow()
            case _ => throw ExternConversionException("unsupported")
        }
    }
    public static func toExtern<R>(v: R): Extern<RTB> { Extern<RTB>(v) }
}

func sink1(p: Extern<RT1>) {
    let back = RT2.fromExtern<Extern<RT1>>(p)
    let _ = back
}

@Test
public class CrossRuntimeTest {
    @TestCase
    func targetToExternAndNestedDispatch(): Unit {
        let v2 = RT2.toExtern<Int64>(7)
        gTrace = "cross:"
        sink1(v2)
        @Expect(gTrace, "cross:RT1.toExtern;")

        let inner = RTA.toExtern<Int64>(0)
        let outer = RTB.toExtern<Extern<RTA>>(inner)
        gTrace = "cross2:"
        let viaB = outer.name
        let extracted: Extern<RTA> = RTB.fromExtern<Extern<RTA>>(viaB)
        let vv = extracted.id
        @Expect(gTrace, "cross2:RTB.memberAccess name;RTB.fromExtern;RTA.memberAccess id;")
        @Expect(RTA.fromExtern<Int64>(vv), 5)
    }
}
