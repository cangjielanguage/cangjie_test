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
class Test_TC_LMAPI_JSON_STR {
    // JSON-045: init wraps a region string without copying out
    @TestCase
    func json045_initWrapsRegion(): Unit {
        let raw: String @local! = "ab"
        let value: JsonString @local! = JsonString(raw) @local!
        let payload: String @local! = value.getValue()
        @Expect(payload == "ab")
    }

    // JSON-046: getValue on the exclusive receiver returns region text
    @TestCase
    func json046_exclusiveGetValue(): Unit {
        let raw2: String @local! = "payload"
        let value2: JsonString @local! = JsonString(raw2) @local!
        let payload2: String @local! = value2.getValue()
        @Expect(payload2 == "payload")
    }

    // JSON-047: the @local? overload returns a shared text view
    @TestCase
    func json047_sharedGetValue(): Unit {
        let raw2: String @local! = "payload"
        let value2: JsonString @local! = JsonString(raw2) @local!
        let view: JsonString @local? = value2
        let shared: String @local? = view.getValue()
        @Expect(shared == "payload")
    }

    // JSON-048: kind is JsString
    @TestCase
    func json048_kind(): Unit {
        let raw: String @local! = "ab"
        let value: JsonString @local! = JsonString(raw) @local!
        let isJsString = match (value.kind()) {
            case JsonKind.JsString => true
            case _ => false
        }
        @Expect(isJsString, true)
    }

    // JSON-049: toString escapes & as the six-char u0026 sequence
    @TestCase
    func json049_ampEscape(): Unit {
        let amp: String @local! = "a&b"
        let ampValue: JsonString @local! = JsonString(amp) @local!
        let ampView: JsonString @local? = ampValue
        @Expect(ampView.toString() == "\"a\\u0026b\"")
    }

    // JSON-050: toJsonString escapes embedded double quotes
    @TestCase
    func json050_quoteEscape(): Unit {
        let quoted: String @local! = "say \"hi\""
        let quotedValue: JsonString @local! = JsonString(quoted) @local!
        @Expect(quotedValue.toJsonString() == "\"say \\\"hi\\\"\"")
    }

    // JSON-051: toStringWithoutEscaping keeps & literal
    @TestCase
    func json051_noEscaping(): Unit {
        let amp: String @local! = "a&b"
        let ampValue: JsonString @local! = JsonString(amp) @local!
        @Expect(ampValue.toStringWithoutEscaping() == "\"a&b\"")
    }

    // JSON-052: toJsonStringWithoutEscaping keeps & and angle brackets
    @TestCase
    func json052_toJsonNoEscaping(): Unit {
        let angle: String @local! = "a&b<c>"
        let angleValue: JsonString @local! = JsonString(angle) @local!
        @Expect(angleValue.toJsonStringWithoutEscaping() == "\"a&b<c>\"")
    }
}
