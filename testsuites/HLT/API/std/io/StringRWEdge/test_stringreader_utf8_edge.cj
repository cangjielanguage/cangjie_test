/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.io.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func strOfB(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func kindOfR(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return e.toString()
    }
}

func expectLine(l: Option<String>, want: String): Bool {
    if (let Some(v) <- l) {
        return v == want
    }
    return false
}

@Test
class TestStringReaderUtf8Edges {
    @TestCase
    func multibyteRuneSplitAcrossInternalBufferBoundary(): Unit {
        let payload = Array<Byte>(4106, repeat: 0)
        for (i in 0..4095) {
            payload[i] = 97
        }
        payload[4095] = 0xE4
        payload[4096] = 0xBD
        payload[4097] = 0xA0
        payload[4098] = 0xE5
        payload[4099] = 0xA5
        payload[4100] = 0xBD
        payload[4101] = 116
        payload[4102] = 97
        payload[4103] = 105
        payload[4104] = 108
        payload[4105] = 33
        let sr = StringReader(ByteBuffer(payload))
        @Expect(sr.readToEnd(), strOfB(payload))
    }

    @TestCase
    func readlnLineLongerThanBuffer(): Unit {
        let longLine = Array<Byte>(10002, repeat: 0)
        for (i in 0..10000) {
            longLine[i] = 97
        }
        longLine[10000] = 10
        longLine[10001] = 98
        let sr = StringReader(ByteBuffer(longLine))
        let ln = sr.readln()
        var ok = false
        if (let Some(v) <- ln) {
            ok = v.size == 10000
        }
        @Expect(ok, true)
        @Expect(sr.readln().getOrThrow(), "b")
    }

    @TestCase
    func crlfAndCrSeparators(): Unit {
        let sr = StringReader(ByteBuffer("a\r\nb\rc".toArray()))
        @Expect(expectLine(sr.readln(), "a"), true)
        @Expect(expectLine(sr.readln(), "b"), true)
        @Expect(expectLine(sr.readln(), "c"), true)
        @Expect(sr.readln() == None, true)
    }

    @TestCase
    func emptyLinesPreserved(): Unit {
        let sr = StringReader(ByteBuffer("a\n\nb".toArray()))
        @Expect(expectLine(sr.readln(), "a"), true)
        @Expect(expectLine(sr.readln(), ""), true)
        @Expect(expectLine(sr.readln(), "b"), true)
    }

    @TestCase
    func trailingNewlineNoPhantomLine(): Unit {
        let sr = StringReader(ByteBuffer("a\n".toArray()))
        @Expect(expectLine(sr.readln(), "a"), true)
        @Expect(sr.readln() == None, true)
    }

    @TestCase
    func noTrailingNewlineStillDelivered(): Unit {
        let sr = StringReader(ByteBuffer("abc".toArray()))
        @Expect(expectLine(sr.readln(), "abc"), true)
        @Expect(sr.readln() == None, true)
    }

    @TestCase
    func readUntilRuneIncludesDelimiter(): Unit {
        let sr = StringReader(ByteBuffer("Hello,World".toArray()))
        @Expect(sr.readUntil(r',').getOrThrow(), "Hello,")
    }

    @TestCase
    func readUntilPredicateIncludesMatch(): Unit {
        let sr = StringReader(ByteBuffer("Hello World".toArray()))
        @Expect(sr.readUntil({x => x == r' '}).getOrThrow(), "Hello ")
    }

    @TestCase
    func readUntilAbsentCharReadsToEnd(): Unit {
        let sr = StringReader(ByteBuffer("abc".toArray()))
        @Expect(sr.readUntil(r'z').getOrThrow(), "abc")
        @Expect(sr.readUntil(r'a') == None, true)
    }

    @TestCase
    func invalidUtf8ThrowsContentFormat(): Unit {
        let bad = ByteBuffer()
        bad.write([0xC3, 0x28, 0x48, 0x65])
        let sr = StringReader(bad)
        @Expect(kindOfR { sr.readToEnd() }.startsWith("ContentFormatException"), true)
    }

    @TestCase
    func linesIteratorParity(): Unit {
        let sr = StringReader(ByteBuffer("Hello\nWorld\nCangjie".toArray()))
        var acc = ArrayList<String>()
        for (line in sr.lines()) {
            acc.add(line)
        }
        let ia = acc.toArray()
        @Expect(ia.size, 3)
        @Expect(ia[0], "Hello")
        @Expect(ia[1], "World")
        @Expect(ia[2], "Cangjie")
    }

    @TestCase
    func linesOverEmptyStreamYieldsNothing(): Unit {
        let sr = StringReader(ByteBuffer(Array<Byte>()))
        var count = 0
        for (_ in sr.lines()) {
            count += 1
        }
        @Expect(count, 0)
        @Expect(sr.readToEnd(), "")
    }
}
