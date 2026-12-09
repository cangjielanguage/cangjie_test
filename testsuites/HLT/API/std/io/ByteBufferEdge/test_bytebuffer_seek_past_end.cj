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
import std.unittest.*
import std.unittest.testmacro.*

func strOf(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func typeName(e: Exception): String {
    let s = e.toString()
    var i = 0
    while (i < s.size && s[i] != 58) {
        i += 1
    }
    if (i < s.size) {
        return strOf(s.toArray().slice(0, i))
    }
    return s
}

func kindOf(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return typeName(e)
    }
}

@Test
class TestByteBufferSeekPastEnd {
    @TestCase
    func redSeekPastEndReadByteShouldReturnNone(): Unit {
        let bb = ByteBuffer("abc".toArray())
        bb.seek(SeekPosition.Current(11))
        var noneSeen = false
        var kind = "NO-THROW"
        try {
            let b = bb.readByte()
            if (b == None) {
                noneSeen = true
            }
        } catch (e: Exception) {
            kind = typeName(e)
        }
        @Expect(noneSeen, true)
        @Expect(kind, "NO-THROW")
    }

    @TestCase
    func redSeekPastEndBytesShouldReturnEmptySlice(): Unit {
        let bb = ByteBuffer("abc".toArray())
        bb.seek(SeekPosition.Current(11))
        var size = -1
        var kind = "NO-THROW"
        try {
            size = bb.bytes().size
        } catch (e: Exception) {
            kind = typeName(e)
        }
        @Expect(size, 0)
        @Expect(kind, "NO-THROW")
    }

    @TestCase
    func seekPastEndReadThrowsIllegalArgument(): Unit {
        let bb = ByteBuffer("abc".toArray())
        bb.seek(SeekPosition.Current(11))
        let kind = kindOf { bb.read(Array<Byte>(2, repeat: 0)) }
        @Expect(kind, "IllegalArgumentException")
    }

    @TestCase
    func seekPastEndPositionLegal(): Unit {
        let bb = ByteBuffer("abc".toArray())
        let ret = bb.seek(SeekPosition.Current(11))
        @Expect(ret, 11)
        @Expect(bb.position, 11)
        @Expect(bb.length, 3)
    }

    @TestCase
    func redSeekPastEndRemainShouldNotBeNegative(): Unit {
        let bb = ByteBuffer("abc".toArray())
        bb.seek(SeekPosition.Current(11))
        @Expect(bb.remainLength, 0)
    }
}

@Test
class TestByteBufferSeekMatrix {
    @TestCase
    func beginNegativeThrowsExactMessage(): Unit {
        let bb = ByteBuffer("abc".toArray())
        var msg = ""
        try {
            bb.seek(SeekPosition.Begin(-1))
        } catch (e: IOException) {
            msg = e.message
        }
        @Expect(msg, "Failed to seek: position '-1' is before the beginning of the stream.")
    }

    @TestCase
    func currentNegativeThrowsExactMessage(): Unit {
        let bb = ByteBuffer("abc".toArray())
        var msg = ""
        try {
            bb.seek(SeekPosition.Current(-100))
        } catch (e: IOException) {
            msg = e.message
        }
        @Expect(msg, "Failed to seek: position '-100' is before the beginning of the stream.")
    }

    @TestCase
    func endBeyondDataLegal(): Unit {
        let bb = ByteBuffer("abc".toArray())
        let ret = bb.seek(SeekPosition.End(1))
        @Expect(ret, 4)
        @Expect(bb.position, 4)
    }

    @TestCase
    func endNegativeIntoData(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        let ret = bb.seek(SeekPosition.End(-2))
        @Expect(ret, 4)
        @Expect(strOf(bb.bytes()), "ef")
    }

    @TestCase
    func endZeroAtEndAndReadZero(): Unit {
        let bb = ByteBuffer("abc".toArray())
        let ret = bb.seek(SeekPosition.End(0))
        @Expect(ret, 3)
        let buf = Array<Byte>(2, repeat: 0)
        @Expect(bb.read(buf), 0)
    }
}

@Test
class TestByteBufferSetLength {
    @TestCase
    func setLengthShrinkKeepsCursor(): Unit {
        let bb = ByteBuffer("Hello World".toArray())
        bb.setLength(5)
        @Expect(strOf(bb.bytes()), "Hello")
        @Expect(bb.length, 5)
        @Expect(bb.position, 0)
    }

    @TestCase
    func setLengthNegativeThrowsExactMessage(): Unit {
        let bb = ByteBuffer("abc".toArray())
        var msg = ""
        try {
            bb.setLength(-1)
        } catch (e: IllegalArgumentException) {
            msg = e.message
        }
        @Expect(msg, "Invalid argument 'length': expected a non-negative value, got '-1'.")
    }

    @TestCase
    func setLengthOverflowThrows(): Unit {
        let bb = ByteBuffer("abc".toArray())
        let kind = kindOf { bb.setLength(Int64.Max + 1) }
        @Expect(kind, "OverflowException")
    }

    @TestCase
    func setLengthGrowFillsZeroBytes(): Unit {
        let bb = ByteBuffer("abc".toArray())
        bb.setLength(6)
        let got = bb.bytes()
        @Expect(got.size, 6)
        var allMatch = got.size == 6 && got[0] == 97 && got[1] == 98 && got[2] == 99 &&
            got[3] == 0 && got[4] == 0 && got[5] == 0
        @Expect(allMatch, true)
        @Expect(bb.position, 0)
    }
}
