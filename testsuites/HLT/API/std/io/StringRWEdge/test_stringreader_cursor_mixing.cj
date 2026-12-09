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

func lineIsN(l: Option<String>, want: String): Bool {
    if (let Some(v) <- l) {
        return v == want
    }
    false
}

func optStrN(o: Option<String>): String {
    if (let Some(v) <- o) {
        return "Some(${v})"
    }
    "None"
}

@Test
class TestStringReaderCursorMixing {
    @TestCase
    func readThenReadlnMixing(): Unit {
        let sr = StringReader(ByteBuffer("ab\ncd\nef".toArray()))
        let c1 = sr.read()
        let l1 = sr.readln()
        let l2 = sr.readln()
        @Expect(c1, Some(r'a'))
        @Expect(lineIsN(l1, "b"), true)
        @Expect(lineIsN(l2, "cd"), true)
    }

    @TestCase
    func readlnThenReadMixing(): Unit {
        let sr = StringReader(ByteBuffer("ab\ncd".toArray()))
        @Expect(lineIsN(sr.readln(), "ab"), true)
        @Expect(sr.read(), Some(r'c'))
        @Expect(sr.read(), Some(r'd'))
        @Expect(sr.read() == None, true)
    }

    @TestCase
    func readUntilThenReadlnMixing(): Unit {
        let sr = StringReader(ByteBuffer("ab\ncd".toArray()))
        @Expect(sr.readUntil(r'\n').getOrThrow(), "ab\n")
        @Expect(lineIsN(sr.readln(), "cd"), true)
    }

    @TestCase
    func linesAfterPartialRead(): Unit {
        let sr = StringReader(ByteBuffer("ab\ncd\nef".toArray()))
        let _ = sr.read()
        var rest = ArrayList<String>()
        for (line in sr.lines()) {
            rest.add(line)
        }
        let ra = rest.toArray()
        @Expect(ra.size, 3)
        @Expect(ra[0], "b")
        @Expect(ra[1], "cd")
        @Expect(ra[2], "ef")
    }

    @TestCase
    func readToEndDoesNotTranslateNewlines(): Unit {
        let sr = StringReader(ByteBuffer("a\r\nb".toArray()))
        @Expect(sr.readToEnd(), "a\r\nb")
    }

    @TestCase
    func doubleCrThenLfShape(): Unit {
        let sr = StringReader(ByteBuffer("a\r\r\nb".toArray()))
        @Expect(lineIsN(sr.readln(), "a"), true)
        @Expect(lineIsN(sr.readln(), ""), true)
        @Expect(lineIsN(sr.readln(), "b"), true)
        @Expect(sr.readln() == None, true)
    }

    @TestCase
    func lfThenCrShape(): Unit {
        let sr = StringReader(ByteBuffer("a\n\rb".toArray()))
        @Expect(lineIsN(sr.readln(), "a"), true)
        @Expect(lineIsN(sr.readln(), ""), true)
        @Expect(lineIsN(sr.readln(), "b"), true)
    }

    @TestCase
    func crlfStraddlesInternalBufferBoundary(): Unit {
        let payload = Array<Byte>(4098, repeat: 0)
        for (i in 0..4095) {
            payload[i] = 97
        }
        payload[4095] = 13
        payload[4096] = 10
        payload[4097] = 120
        let sr = StringReader(ByteBuffer(payload))
        let l1 = sr.readln()
        var ok = false
        if (let Some(v) <- l1) {
            ok = v.size == 4095
        }
        @Expect(ok, true)
        @Expect(lineIsN(sr.readln(), "x"), true)
        @Expect(sr.readln() == None, true)
    }
}
