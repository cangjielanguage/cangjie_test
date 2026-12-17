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
class Test_TC_LMAPI_JSON_NUM {
    // JSON-030: JsonInt init wraps the scalar
    @TestCase
    func json030_intInit(): Unit {
        let value: JsonInt @local! = JsonInt(7) @local!
        @Expect(value.getValue(), 7)
    }

    // JSON-031: getValue through the @local? view returns a plain Int64
    @TestCase
    func json031_sharedGetValue(): Unit {
        let value: JsonInt @local! = JsonInt(7) @local!
        let view: JsonInt @local? = value
        let payload: Int64 = view.getValue()
        @Expect(payload, 7)
    }

    // JSON-032: kind is JsInt
    @TestCase
    func json032_kind(): Unit {
        let value: JsonInt @local! = JsonInt(7) @local!
        let isJsInt = match (value.kind()) {
            case JsonKind.JsInt => true
            case _ => false
        }
        @Expect(isJsInt, true)
    }

    // JSON-033: negative scalar serializes bare
    @TestCase
    func json033_negativeBare(): Unit {
        let neg: JsonInt @local! = JsonInt(-7) @local!
        let negView: JsonInt @local? = neg
        @Expect(negView.toString() == "-7")
    }

    // JSON-034: toJsonString agrees with toString on scalars
    @TestCase
    func json034_toJsonString(): Unit {
        let value: JsonInt @local! = JsonInt(7) @local!
        @Expect(value.toJsonString() == "7")
    }

    // JSON-035: toStringWithoutEscaping on the negative scalar
    @TestCase
    func json035_noEscaping(): Unit {
        let neg: JsonInt @local! = JsonInt(-7) @local!
        @Expect(neg.toStringWithoutEscaping() == "-7")
    }

    // JSON-036: toJsonStringWithoutEscaping
    @TestCase
    func json036_toJsonNoEscaping(): Unit {
        let value: JsonInt @local! = JsonInt(7) @local!
        @Expect(value.toJsonStringWithoutEscaping() == "7")
    }

    // JSON-037: JsonFloat init wraps a Float64
    @TestCase
    func json037_floatInit(): Unit {
        let flo: JsonFloat @local! = JsonFloat(1.5) @local!
        @Expect(flo.getValue(), 1.5)
    }

    // JSON-038: Int64 overload widens into JsonFloat
    @TestCase
    func json038_intWidening(): Unit {
        let fromInt: JsonFloat @local! = JsonFloat(42) @local!
        @Expect(fromInt.getValue(), 42.0)
    }

    // JSON-039: getValue through the @local? view returns a plain Float64
    @TestCase
    func json039_sharedGetValue(): Unit {
        let quarter: JsonFloat @local! = JsonFloat(2.25) @local!
        let quarterView: JsonFloat @local? = quarter
        let floPayload: Float64 = quarterView.getValue()
        @Expect(floPayload, 2.25)
    }

    // JSON-040: kind is JsFloat regardless of the init overload used
    @TestCase
    func json040_kindOfWidened(): Unit {
        let fromInt: JsonFloat @local! = JsonFloat(42) @local!
        let isJsFloat = match (fromInt.kind()) {
            case JsonKind.JsFloat => true
            case _ => false
        }
        @Expect(isJsFloat, true)
    }

    // JSON-041: toString keeps the Float64 six-decimal text
    @TestCase
    func json041_floatToString(): Unit {
        let flo: JsonFloat @local! = JsonFloat(1.5) @local!
        let floText: JsonFloat @local? = flo
        @Expect(floText.toString() == "1.500000")
    }

    // JSON-042: toJsonString keeps trailing zeros
    @TestCase
    func json042_toJsonTrailingZeros(): Unit {
        let fromInt: JsonFloat @local! = JsonFloat(42) @local!
        @Expect(fromInt.toJsonString() == "42.000000")
    }

    // JSON-043: toStringWithoutEscaping on JsonFloat(0)
    @TestCase
    func json043_zeroNoEscaping(): Unit {
        let zero: JsonFloat @local! = JsonFloat(0) @local!
        @Expect(zero.toStringWithoutEscaping() == "0.000000")
    }

    // JSON-044: toJsonStringWithoutEscaping keeps the sign
    @TestCase
    func json044_signedNoEscaping(): Unit {
        let signed: JsonFloat @local! = JsonFloat(-1.25) @local!
        @Expect(signed.toJsonStringWithoutEscaping() == "-1.250000")
    }

    // constraint: asInt on a JsonFloat raises JsonException
    @TestCase
    func intFromFloatConstraint(): Unit {
        let boxed: JsonValue @local! = JsonFloat(2.5) @local!
        var e = @ExpectThrows[JsonException](boxed.asInt())
        @Expect(e?.message, Some("Fail to convert to JsonInt"))
    }
}
