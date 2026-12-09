/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt --experimental %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

class IntRT <: ForeignRuntime<IntRT> {
    public static func memberAccess(e: Extern<IntRT>, field: String): Extern<IntRT> { return e }
    public static func indexedAccess(e: Extern<IntRT>, index: Any): Extern<IntRT> { return e }
    public static func memberUpdate(e: Extern<IntRT>, field: String, value: Any): Unit {}
    public static func indexedUpdate(e: Extern<IntRT>, index: Any, value: Any): Unit {}
    public static func functionCall(e: Extern<IntRT>, args: Array<Any>): Extern<IntRT> { return e }
    public static func fromExtern<R>(h: Extern<IntRT>): R {
        let r = Extern.getPayload(h) as R
        match (r) {
            case Some(v) => return v
            case None => throw ForeignRuntimeException("payload not R")
        }
    }
    public static func toExtern<R>(v: R): Extern<IntRT> { return Extern<IntRT>(v) }
}

@Test
class TestForeignRuntimeExtern {
    @TestCase
    func payloadRoundtrip(): Unit {
        let e = Extern<IntRT>(42)
        let back = Extern.getPayload(e) as Int64 ?? 0
        @Expect(back, 42)
    }

    @TestCase
    func staticConversions(): Unit {
        let e = Extern<IntRT>(42)
        @Expect(IntRT.fromExtern<Int64>(e), 42)
        let e2 = IntRT.toExtern(42)
        @Expect((Extern.getPayload(e2) as Int64 ?? 0), 42)
    }

    @TestCase
    func memberIndexedDispatch(): Unit {
        let e = Extern<IntRT>(42)
        @Expect((Extern.getPayload(IntRT.memberAccess(e, "field")) as Int64 ?? 0), 42)
        @Expect((Extern.getPayload(IntRT.indexedAccess(e, 0)) as Int64 ?? 0), 42)
        IntRT.memberUpdate(e, "f", 1)
        IntRT.indexedUpdate(e, 0, 1)
        @Expect(true, true)
    }
}
