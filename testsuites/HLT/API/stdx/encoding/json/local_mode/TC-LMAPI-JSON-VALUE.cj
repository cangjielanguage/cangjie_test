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
class Test_TC_LMAPI_JSON_VALUE {
    // JSON-001: init reaches the sealed base through the subclass chain
    @TestCase
    func json001_initSealedChain(): Unit {
        let value: JsonValue @local! = JsonInt(4) @local!
        @Expect(value.toString() == "4")
    }

    // JSON-002: toString through a @local? shared view
    @TestCase
    func json002_sharedToString(): Unit {
        let text: JsonValue @local! = JsonString("ab") @local!
        let view: JsonValue @local? = text
        @Expect(view.toString() == "\"ab\"")
    }

    // JSON-003: toJsonString on the exclusive receiver
    @TestCase
    func json003_toJsonString(): Unit {
        let seven: JsonValue @local! = JsonInt(7) @local!
        @Expect(seven.toJsonString() == "7")
    }

    // JSON-004: toStringWithoutEscaping keeps & literal
    @TestCase
    func json004_noEscaping(): Unit {
        let amp: JsonValue @local! = JsonString("a&b") @local!
        @Expect(amp.toStringWithoutEscaping() == "\"a&b\"")
    }

    // JSON-005: toJsonStringWithoutEscaping on JsonNull
    @TestCase
    func json005_nullNoEscaping(): Unit {
        let nothing: JsonValue @local! = JsonNull() @local!
        @Expect(nothing.toJsonStringWithoutEscaping() == "null")
    }

    // JSON-006: fromStr on exclusive text parses into the region
    @TestCase
    func json006_fromStrExclusive(): Unit {
        let source: String @local! = "[1,2]"
        let parsed: JsonValue @local! = JsonValue.fromStr(source)
        let array: JsonArray @local! = parsed.asArray()
        @Expect(array.size(), 2)
        @Expect(array.toString() == "[1,2]")
    }

    // JSON-007: fromStr copies shared text, result outlives the view
    @TestCase
    func json007_fromStrSharedText(): Unit {
        let owned: String @local! = "{\"k\":1}"
        let shared: String @local? = owned
        let obj: JsonValue @local! = JsonValue.fromStr(shared)
        let object: JsonObject @local! = obj.asObject()
        let key: String @local! = "k"
        @Expect(object[key].asInt().getValue(), 1)
    }

    // JSON-008: kind reports the dynamic JsonKind
    @TestCase
    func json008_kind(): Unit {
        let flo: JsonValue @local! = JsonFloat(1.5) @local!
        let isJsFloat = match (flo.kind()) {
            case JsonKind.JsFloat => true
            case _ => false
        }
        @Expect(isJsFloat, true)
    }

    // JSON-009: estimateCapacity upper bounds (JsonInt 22, JsonString("ab") 4)
    @TestCase
    func json009_estimateCapacity(): Unit {
        let seven: JsonValue @local! = JsonInt(7) @local!
        let text: JsonValue @local! = JsonString("ab") @local!
        @Expect(seven.estimateCapacity(), 22)
        @Expect(text.estimateCapacity(), 4)
    }

    // JSON-010: asNull narrows a parsed null
    @TestCase
    func json010_asNull(): Unit {
        let nullSource: String @local! = "null"
        @Expect(JsonValue.fromStr(nullSource).asNull().toString() == "null")
    }

    // JSON-011: asBool + getValue
    @TestCase
    func json011_asBool(): Unit {
        let boolSource: String @local! = "true"
        @Expect(JsonValue.fromStr(boolSource).asBool().getValue(), true)
    }

    // JSON-012: asInt + getValue
    @TestCase
    func json012_asInt(): Unit {
        let intSource: String @local! = "-42"
        @Expect(JsonValue.fromStr(intSource).asInt().getValue(), -42)
    }

    // JSON-013: asFloat identity + JsonInt widening
    @TestCase
    func json013_asFloat(): Unit {
        let floatSource: String @local! = "1.5"
        @Expect(JsonValue.fromStr(floatSource).asFloat().getValue(), 1.5)
        let widenSource: String @local! = "2"
        @Expect(JsonValue.fromStr(widenSource).asFloat().getValue(), 2.0)
    }

    // JSON-014: asString + raw unquoted getValue
    @TestCase
    func json014_asString(): Unit {
        let strSource: String @local! = "\"payload\""
        @Expect(JsonValue.fromStr(strSource).asString().getValue() == "payload")
    }

    // JSON-015: asArray narrows to the same container
    @TestCase
    func json015_asArray(): Unit {
        let arrSource: String @local! = "[1,2]"
        let narrow: JsonArray @local! = JsonValue.fromStr(arrSource).asArray()
        @Expect(narrow[0].toString() == "1")
    }

    // JSON-016: asObject narrows to the same container
    @TestCase
    func json016_asObject(): Unit {
        let objSource: String @local! = "{\"k\":1}"
        @Expect(JsonValue.fromStr(objSource).asObject().size(), 1)
    }

    // constraint: asInt on a non-int raises JsonException
    @TestCase
    func kindMismatchConstraint(): Unit {
        let wrong: JsonValue @local! = JsonString("nope") @local!
        var e = @ExpectThrows[JsonException](wrong.asInt())
        @Expect(e?.message, Some("Fail to convert to JsonInt"))
    }
}
