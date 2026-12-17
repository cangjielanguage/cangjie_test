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
class Test_TC_LMAPI_JSON_ARRAY {
    // JSON-053: empty array init, size 0, serializes as []
    @TestCase
    func json053_emptyInit(): Unit {
        let array: JsonArray @local! = JsonArray() @local!
        @Expect(array.size(), 0)
        @Expect(array.toString() == "[]")
    }

    // JSON-054: ArrayList-backed init shares storage with the list
    @TestCase
    func json054_arrayListBacked(): Unit {
        let items: ArrayList<JsonValue> @local! = ArrayList<JsonValue>() @local!
        let backed: JsonArray @local! = JsonArray(items) @local!
        items.add(JsonInt(5) @local!)
        @Expect(backed.size(), 1)
        @Expect(backed[0].toString() == "5")
    }

    // JSON-055: Array init copies slots, later source writes stay invisible
    @TestCase
    func json055_arrayInitCopies(): Unit {
        let first: JsonValue @local! = JsonInt(1) @local!
        let second: JsonValue @local! = JsonInt(2) @local!
        let source: Array<JsonValue> @local! = [first, second]
        let copied: JsonArray @local! = JsonArray(source) @local!
        source[1] = JsonInt(9) @local!
        @Expect(copied.size(), 2)
        @Expect(copied[1].toString() == "2")
    }

    // JSON-056: kind is JsArray
    @TestCase
    func json056_kind(): Unit {
        let array: JsonArray @local! = JsonArray() @local!
        let isJsArray = match (array.kind()) {
            case JsonKind.JsArray => true
            case _ => false
        }
        @Expect(isJsArray, true)
    }

    // JSON-057: default two-space indent on the exclusive receiver
    @TestCase
    func json057_defaultIndent(): Unit {
        let array: JsonArray @local! = JsonArray() @local!
        array.add(JsonInt(1) @local!)
        array.add(JsonInt(2) @local!)
        @Expect(array.toJsonString() == "[\n  1,\n  2\n]")
    }

    // JSON-058: the shared overload returns a plain heap String
    @TestCase
    func json058_sharedToJsonString(): Unit {
        let single: JsonArray @local! = JsonArray() @local!
        single.add(JsonInt(1) @local!)
        let singleView: JsonArray @local? = single
        @Expect(singleView.toJsonString(), "[\n  1\n]")
    }

    // JSON-059: exclusive toJsonStringWithoutEscaping keeps & literal
    @TestCase
    func json059_exclusiveNoEscaping(): Unit {
        let ampText: String @local! = "a&b"
        let ampArray: JsonArray @local! = JsonArray() @local!
        ampArray.add(JsonString(ampText) @local!)
        @Expect(ampArray.toJsonStringWithoutEscaping() == "[\n  \"a&b\"\n]")
    }

    // JSON-060: shared toJsonStringWithoutEscaping returns a heap String
    @TestCase
    func json060_sharedNoEscaping(): Unit {
        let ampText: String @local! = "a&b"
        let ampArray2: JsonArray @local! = JsonArray() @local!
        ampArray2.add(JsonString(ampText) @local!)
        let ampView2: JsonArray @local? = ampArray2
        @Expect(ampView2.toJsonStringWithoutEscaping(), "[\n  \"a&b\"\n]")
    }

    // JSON-061: depth 1 shifts elements by two extra spaces
    @TestCase
    func json061_depthIndent(): Unit {
        let depthArray: JsonArray @local! = JsonArray() @local!
        depthArray.add(JsonInt(1) @local!)
        @Expect(depthArray.toJsonString(1) == "[\n    1\n  ]")
    }

    // JSON-062: the shared overload accepts a shared indent
    @TestCase
    func json062_sharedIndent(): Unit {
        let indentArray: JsonArray @local! = JsonArray() @local!
        indentArray.add(JsonInt(1) @local!)
        let indentView: JsonArray @local? = indentArray
        let space: String @local? = "  "
        @Expect(indentView.toJsonString(0, indent: space), "[\n  1\n]")
    }

    // JSON-063: single-space indent through the named indent argument
    @TestCase
    func json063_singleSpaceIndent(): Unit {
        let narrowArray: JsonArray @local! = JsonArray() @local!
        narrowArray.add(JsonInt(1) @local!)
        @Expect(narrowArray.toJsonStringWithoutEscaping(0, indent: " ") == "[\n 1\n]")
    }

    // JSON-064: shared toJsonStringWithoutEscaping on a null element
    @TestCase
    func json064_sharedNullElement(): Unit {
        let nullArray: JsonArray @local! = JsonArray() @local!
        nullArray.add(JsonNull() @local!)
        let nullView: JsonArray @local? = nullArray
        @Expect(nullView.toJsonStringWithoutEscaping(0), "[\n  null\n]")
    }

    // JSON-065: compact toString through the shared view
    @TestCase
    func json065_compactToString(): Unit {
        let compact: JsonArray @local! = JsonArray() @local!
        compact.add(JsonInt(1) @local!)
        compact.add(JsonInt(2) @local!)
        let compactView: JsonArray @local? = compact
        @Expect(compactView.toString() == "[1,2]")
    }

    // JSON-066: compact without escaping on the exclusive receiver
    @TestCase
    func json066_exclusiveCompactNoEscape(): Unit {
        let ampText: String @local! = "a&b"
        let ampCompact: JsonArray @local! = JsonArray() @local!
        ampCompact.add(JsonString(ampText) @local!)
        @Expect(ampCompact.toStringWithoutEscaping() == "[\"a&b\"]")
    }

    // JSON-067: compact without escaping through the shared view
    @TestCase
    func json067_sharedCompactNoEscape(): Unit {
        let ampText: String @local! = "a&b"
        let ampCompact2: JsonArray @local! = JsonArray() @local!
        ampCompact2.add(JsonString(ampText) @local!)
        let ampCompactView2: JsonArray @local? = ampCompact2
        @Expect(ampCompactView2.toStringWithoutEscaping(), "[\"a&b\"]")
    }

    // JSON-068: size counts the appended elements
    @TestCase
    func json068_sizeCounts(): Unit {
        let sized: JsonArray @local! = JsonArray() @local!
        sized.add(JsonInt(1) @local!)
        sized.add(JsonInt(2) @local!)
        @Expect(sized.size(), 2)
    }

    // JSON-069: add returns the receiver itself, so chains observe the same array
    @TestCase
    func json069_addReturnsReceiver(): Unit {
        let chained: JsonArray @local! = JsonArray() @local!
        let same: JsonArray @local! = chained.add(JsonInt(1) @local!)
        chained.add(JsonString("x") @local!)
        @Expect(chained.size(), 2)
        @Expect(same.size(), 2)
        @Expect(chained[1].toString() == "\"x\"")
    }

    // JSON-070: exclusive get hits Some in range and None out of range
    @TestCase
    func json070_exclusiveGet(): Unit {
        let probed: JsonArray @local! = JsonArray() @local!
        probed.add(JsonInt(1) @local!)
        @Expect(probed.get(0).isSome(), true)
        @Expect(probed.get(5).isNone(), true)
    }

    // JSON-071: shared get returns a shared Option
    @TestCase
    func json071_sharedGet(): Unit {
        let sharedArr: JsonArray @local! = JsonArray() @local!
        sharedArr.add(JsonString("x") @local!)
        let sharedView: JsonArray @local? = sharedArr
        @Expect(sharedView.get(0).isSome(), true)
        @Expect(sharedView.get(9).isNone(), true)
    }

    // JSON-072: the [] operator on the exclusive receiver
    @TestCase
    func json072_indexOperatorExclusive(): Unit {
        let indexed: JsonArray @local! = JsonArray() @local!
        indexed.add(JsonInt(1) @local!)
        let element: JsonValue @local! = indexed[0]
        @Expect(element.toString() == "1")
    }

    // JSON-073: the [] operator on the shared view
    @TestCase
    func json073_indexOperatorShared(): Unit {
        let indexed: JsonArray @local! = JsonArray() @local!
        indexed.add(JsonInt(1) @local!)
        let indexedView: JsonArray @local? = indexed
        let sharedElement: JsonValue @local? = indexedView[0]
        @Expect(sharedElement.toString() == "1")
    }

    // JSON-074: getItems returns the backing list itself
    @TestCase
    func json074_getItemsBacking(): Unit {
        let grown: JsonArray @local! = JsonArray() @local!
        grown.add(JsonInt(1) @local!)
        let backing: ArrayList<JsonValue> @local! = grown.getItems()
        backing.add(JsonInt(2) @local!)
        @Expect(grown.size(), 2)
        @Expect(grown[1].toString() == "2")
    }

    // JSON-075: shared getItems exposes the list through a shared view
    @TestCase
    func json075_sharedGetItems(): Unit {
        let viewArray: JsonArray @local! = JsonArray() @local!
        viewArray.add(JsonInt(1) @local!)
        let viewOfArray: JsonArray @local? = viewArray
        let sharedItems: ArrayList<JsonValue> @local? = viewOfArray.getItems()
        @Expect(sharedItems.size, 1)
    }

    // constraint: the [] operator raises JsonException when out of range
    @TestCase
    func indexOobConstraint(): Unit {
        let indexed: JsonArray @local! = JsonArray() @local!
        indexed.add(JsonInt(1) @local!)
        var e = @ExpectThrows[JsonException](indexed[9])
        @Expect(e?.message, Some("Index '9' does not exist in JsonArray."))
    }
}
