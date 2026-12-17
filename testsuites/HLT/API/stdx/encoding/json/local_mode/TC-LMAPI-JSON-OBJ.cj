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

import std.collection.*
import stdx.encoding.json.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_JSON_OBJ {
    // JSON-076: empty object init, size 0, serializes as {}
    @TestCase
    func json076_emptyInit(): Unit {
        let object: JsonObject @local! = JsonObject() @local!
        @Expect(object.size(), 0)
        @Expect(object.toString() == "{}")
    }

    // JSON-077: HashMap-backed init shares storage with the map
    @TestCase
    func json077_hashMapBacked(): Unit {
        let fields: HashMap<String, JsonValue> @local! = HashMap<String, JsonValue>() @local!
        let backed: JsonObject @local! = JsonObject(fields) @local!
        let key: String @local! = "k"
        fields.add(key, JsonInt(1) @local!)
        @Expect(backed.size(), 1)
        @Expect(backed[key].toString() == "1")
    }

    // JSON-078: kind is JsObject
    @TestCase
    func json078_kind(): Unit {
        let object: JsonObject @local! = JsonObject() @local!
        let isJsObject = match (object.kind()) {
            case JsonKind.JsObject => true
            case _ => false
        }
        @Expect(isJsObject, true)
    }

    // JSON-079: default two-space indent, colon-space separator
    @TestCase
    func json079_defaultIndent(): Unit {
        let entry: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        entry.put(aKey, JsonInt(1) @local!)
        @Expect(entry.toJsonString(), "{\n  \"a\": 1\n}")
    }

    // JSON-080: the shared overload returns a plain heap String
    @TestCase
    func json080_sharedToJsonString(): Unit {
        let entry2: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        entry2.put(aKey, JsonInt(1) @local!)
        let entryView: JsonObject @local? = entry2
        @Expect(entryView.toJsonString(), "{\n  \"a\": 1\n}")
    }

    // JSON-081: exclusive toJsonStringWithoutEscaping keeps & literal
    @TestCase
    func json081_exclusiveNoEscaping(): Unit {
        let ampObj: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        let ampText: String @local! = "x&y"
        ampObj.put(aKey, JsonString(ampText) @local!)
        @Expect(ampObj.toJsonStringWithoutEscaping(), "{\n  \"a\": \"x&y\"\n}")
    }

    // JSON-082: shared toJsonStringWithoutEscaping returns a heap String
    @TestCase
    func json082_sharedNoEscaping(): Unit {
        let numObj: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        numObj.put(aKey, JsonInt(2) @local!)
        let numView: JsonObject @local? = numObj
        @Expect(numView.toJsonStringWithoutEscaping(), "{\n  \"a\": 2\n}")
    }

    // JSON-083: depth 1 with single-space indent shifts the closing brace
    @TestCase
    func json083_depthIndent(): Unit {
        let depthObj: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        depthObj.put(aKey, JsonInt(1) @local!)
        @Expect(depthObj.toJsonString(1, indent: " "), "{\n  \"a\": 1\n }")
    }

    // JSON-084: shared overload with bracketInNewLine at depth 0
    @TestCase
    func json084_sharedBracketInNewLine(): Unit {
        let bracketObj: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        bracketObj.put(aKey, JsonInt(1) @local!)
        let bracketView: JsonObject @local? = bracketObj
        @Expect(bracketView.toJsonString(0, bracketInNewLine: true), "{\n  \"a\": 1\n}")
    }

    // JSON-085: exclusive toJsonStringWithoutEscaping with explicit indent
    @TestCase
    func json085_exclusiveExplicitIndent(): Unit {
        let tabObj: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        tabObj.put(aKey, JsonInt(1) @local!)
        @Expect(tabObj.toJsonStringWithoutEscaping(0, indent: "  "), "{\n  \"a\": 1\n}")
    }

    // JSON-086: shared toJsonStringWithoutEscaping with default indent
    @TestCase
    func json086_sharedDefaultNoEscaping(): Unit {
        let defObj: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        defObj.put(aKey, JsonInt(1) @local!)
        let defView: JsonObject @local? = defObj
        @Expect(defView.toJsonStringWithoutEscaping(0), "{\n  \"a\": 1\n}")
    }

    // JSON-087: compact toString through the shared view
    @TestCase
    func json087_compactToString(): Unit {
        let compactObj: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        compactObj.put(aKey, JsonInt(1) @local!)
        let compactView: JsonObject @local? = compactObj
        @Expect(compactView.toString() == "{\"a\":1}")
    }

    // JSON-088: compact without escaping on the exclusive receiver
    @TestCase
    func json088_exclusiveCompactNoEscape(): Unit {
        let ampCompact: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        let ampText: String @local! = "x&y"
        ampCompact.put(aKey, JsonString(ampText) @local!)
        @Expect(ampCompact.toStringWithoutEscaping(), "{\"a\":\"x&y\"}")
    }

    // JSON-089: compact without escaping through the shared view
    @TestCase
    func json089_sharedCompactNoEscape(): Unit {
        let plainCompact: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        plainCompact.put(aKey, JsonInt(1) @local!)
        let plainCompactView: JsonObject @local? = plainCompact
        @Expect(plainCompactView.toStringWithoutEscaping(), "{\"a\":1}")
    }

    // JSON-090: size counts fields
    @TestCase
    func json090_sizeCounts(): Unit {
        let entry: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        entry.put(aKey, JsonInt(1) @local!)
        @Expect(entry.size(), 1)
    }

    // JSON-091: containsKey on shared keys, missing key is false
    @TestCase
    func json091_containsKey(): Unit {
        let entry: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        entry.put(aKey, JsonInt(1) @local!)
        let shared: String @local? = "a"
        let missingKey: String @local? = "b"
        @Expect(entry.containsKey(shared), true)
        @Expect(!entry.containsKey(missingKey), true)
    }

    // JSON-092: put with an exclusive key overwrites the same field
    @TestCase
    func json092_putOverwrites(): Unit {
        let over: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        over.put(aKey, JsonInt(1) @local!)
        over.put(aKey, JsonInt(2) @local!)
        @Expect(over.size(), 1)
        @Expect(over[aKey].asInt().getValue(), 2)
    }

    // JSON-093: put with a shared key copies it into the object
    @TestCase
    func json093_putSharedKey(): Unit {
        let sharedPut: JsonObject @local! = JsonObject() @local!
        let sharedKey: String @local? = "a"
        sharedPut.put(sharedKey, JsonInt(1) @local!)
        let probeKey: String @local! = "a"
        @Expect(sharedPut.containsKey(probeKey), true)
        @Expect(sharedPut[probeKey].asInt().getValue(), 1)
    }

    // JSON-094: exclusive get hits Some in range and None on a missing key
    @TestCase
    func json094_exclusiveGet(): Unit {
        let probed: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        probed.put(aKey, JsonInt(1) @local!)
        let absent: String @local! = "b"
        @Expect(probed.get(aKey).isSome(), true)
        @Expect(probed.get(absent).isNone(), true)
    }

    // JSON-095: shared get with a shared key returns a shared Option
    @TestCase
    func json095_sharedGet(): Unit {
        let sharedGet: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        sharedGet.put(aKey, JsonInt(1) @local!)
        let sharedGetView: JsonObject @local? = sharedGet
        let sharedKey: String @local? = "a"
        @Expect(sharedGetView.get(sharedKey).isSome(), true)
    }

    // JSON-096: the [] operator on the exclusive receiver
    @TestCase
    func json096_indexOperatorExclusive(): Unit {
        let indexed: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        indexed.put(aKey, JsonInt(1) @local!)
        @Expect(indexed[aKey].toString() == "1")
    }

    // JSON-097: the [] operator on the shared view with a shared key
    @TestCase
    func json097_indexOperatorShared(): Unit {
        let sharedGet: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        sharedGet.put(aKey, JsonInt(1) @local!)
        let sharedGetView: JsonObject @local? = sharedGet
        let sharedKey: String @local? = "a"
        let sharedVal: JsonValue @local? = sharedGetView[sharedKey]
        @Expect(sharedVal.toString() == "1")
    }

    // JSON-098: getFields returns the backing map itself
    @TestCase
    func json098_getFieldsBacking(): Unit {
        let grown: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        let backing: HashMap<String, JsonValue> @local! = grown.getFields()
        backing.add(aKey, JsonInt(1) @local!)
        @Expect(grown.size(), 1)
        @Expect(grown[aKey].toString() == "1")
    }

    // JSON-099: shared getFields exposes the map through a shared view
    @TestCase
    func json099_sharedGetFields(): Unit {
        let viewObj: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        viewObj.put(aKey, JsonInt(1) @local!)
        let viewOfObj: JsonObject @local? = viewObj
        let sharedFields: HashMap<String, JsonValue> @local? = viewOfObj.getFields()
        @Expect(sharedFields.size, 1)
    }

    // constraint: the [] operator raises JsonException on a missing key
    @TestCase
    func missingKeyConstraint(): Unit {
        let probed: JsonObject @local! = JsonObject() @local!
        let aKey: String @local! = "a"
        probed.put(aKey, JsonInt(1) @local!)
        let missing: String @local! = "zz"
        var e = @ExpectThrows[JsonException](probed[missing])
        @Expect(e?.message, Some("Key 'zz' does not exist in JsonObject."))
    }
}
