/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %output %f --mock=off %cmp_utest_opt --experimental --enable-local-mode
// RUN-EXEC: %run_stdx %run_opt %output %run_utest_opt %run_args

import stdx.encoding.json.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_JSON_NULLBOOL {
    // JSON-017: JsonNull init serializes as null
    @TestCase
    func json017_nullInit(): Unit {
        let value: JsonNull @local! = JsonNull() @local!
        @Expect(value.toString() == "null")
    }

    // JSON-018: kind is JsNull
    @TestCase
    func json018_kind(): Unit {
        let value: JsonNull @local! = JsonNull() @local!
        let isJsNull = match (value.kind()) {
            case JsonKind.JsNull => true
            case _ => false
        }
        @Expect(isJsNull, true)
    }

    // JSON-019: toString through the @local? view
    @TestCase
    func json019_sharedToString(): Unit {
        let value: JsonNull @local! = JsonNull() @local!
        let view: JsonNull @local? = value
        @Expect(view.toString() == "null")
    }

    // JSON-020: toJsonString on the exclusive receiver
    @TestCase
    func json020_toJsonString(): Unit {
        let value: JsonNull @local! = JsonNull() @local!
        @Expect(value.toJsonString() == "null")
    }

    // JSON-021: toStringWithoutEscaping
    @TestCase
    func json021_noEscaping(): Unit {
        let value: JsonNull @local! = JsonNull() @local!
        @Expect(value.toStringWithoutEscaping() == "null")
    }

    // JSON-022: toJsonStringWithoutEscaping
    @TestCase
    func json022_toJsonNoEscaping(): Unit {
        let value: JsonNull @local! = JsonNull() @local!
        @Expect(value.toJsonStringWithoutEscaping() == "null")
    }

    // JSON-023: JsonBool init wraps the scalar
    @TestCase
    func json023_boolInit(): Unit {
        let flag: JsonBool @local! = JsonBool(true) @local!
        @Expect(flag.getValue(), true)
    }

    // JSON-024: getValue through the @local? view returns a plain Bool
    @TestCase
    func json024_sharedGetValue(): Unit {
        let flag: JsonBool @local! = JsonBool(true) @local!
        let flagView: JsonBool @local? = flag
        let payload: Bool = flagView.getValue()
        @Expect(payload, true)
    }

    // JSON-025: kind is JsBool
    @TestCase
    func json025_kind(): Unit {
        let flag: JsonBool @local! = JsonBool(true) @local!
        let isJsBool = match (flag.kind()) {
            case JsonKind.JsBool => true
            case _ => false
        }
        @Expect(isJsBool, true)
    }

    // JSON-026: false serializes bare, no quotes
    @TestCase
    func json026_falseBare(): Unit {
        let off: JsonBool @local! = JsonBool(false) @local!
        let offView: JsonBool @local? = off
        @Expect(offView.toString() == "false")
    }

    // JSON-027: toJsonString agrees with toString on scalars
    @TestCase
    func json027_toJsonString(): Unit {
        let flag: JsonBool @local! = JsonBool(true) @local!
        @Expect(flag.toJsonString() == "true")
    }

    // JSON-028: toStringWithoutEscaping on false
    @TestCase
    func json028_noEscaping(): Unit {
        let off: JsonBool @local! = JsonBool(false) @local!
        @Expect(off.toStringWithoutEscaping() == "false")
    }

    // JSON-029: toJsonStringWithoutEscaping on true
    @TestCase
    func json029_toJsonNoEscaping(): Unit {
        let flag: JsonBool @local! = JsonBool(true) @local!
        @Expect(flag.toJsonStringWithoutEscaping() == "true")
    }

    // constraint: asBool on a non-bool raises JsonException
    @TestCase
    func boolMismatchConstraint(): Unit {
        let wrong: JsonValue @local! = JsonNull() @local!
        var e = @ExpectThrows[JsonException](wrong.asBool())
        @Expect(e?.message, Some("Fail to convert to JsonBool"))
    }
}
