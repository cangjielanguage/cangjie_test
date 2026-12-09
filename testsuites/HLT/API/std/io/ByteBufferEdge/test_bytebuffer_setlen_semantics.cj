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

func strOfC(b: Array<Byte>): String {
    String.fromUtf8(b)
}

@Test
class TestByteBufferSetLengthCorruption {
    @TestCase
    func redSetLengthGrowAfterGapWriteState(): Unit {
        let bb = ByteBuffer(Array<Byte>(16, repeat: 65))
        bb.seek(SeekPosition.End(11))
        bb.write([1u8, 2u8, 3u8])
        bb.clear()
        bb.seek(SeekPosition.Current(11))
        bb.write([1u8, 2u8, 3u8, 4u8])
        bb.read(Array<Byte>(4, repeat: 0))
        var threw = ""
        try {
            bb.setLength(34)
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw, "")
        @Expect(bb.length, 34)
        @Expect(bb.remainLength, 19)
        var bytesOk = false
        try {
            let got = bb.bytes()
            bytesOk = got.size == 19
        } catch (e: Exception) {
            bytesOk = false
        }
        @Expect(bytesOk, true)
    }

    @TestCase
    func readModeGrowWorks(): Unit {
        let bb = ByteBuffer(Array<Byte>(5, repeat: 65))
        bb.setLength(20)
        @Expect(bb.length, 20)
        @Expect(bb.capacity >= 20, true)
        @Expect(bb.bytes().size, 20)
    }

    @TestCase
    func writeModeGrowBelowCapacityWorks(): Unit {
        let bb = ByteBuffer(Array<Byte>(5, repeat: 65))
        bb.seek(SeekPosition.End(6))
        bb.write([1u8, 2u8, 3u8, 4u8])
        bb.seek(SeekPosition.Begin(bb.length))
        bb.setLength(20)
        @Expect(bb.length, 20)
        @Expect(bb.position, 15)
        @Expect(bb.bytes().size, 5)
    }

    @TestCase
    func gapWriteZeroFillsAndKeepsCursor(): Unit {
        let bb = ByteBuffer("abc".toArray())
        bb.seek(SeekPosition.End(3))
        bb.write("X".toArray())
        @Expect(bb.length, 7)
        @Expect(bb.position, 6)
        bb.seek(SeekPosition.Begin(0))
        let all = Array<Byte>(7, repeat: 0)
        bb.read(all)
        var ok = all[0] == 97 && all[1] == 98 && all[2] == 99 && all[3] == 0 &&
            all[4] == 0 && all[5] == 0 && all[6] == 88
        @Expect(ok, true)
    }

    @TestCase
    func writeWithinDataAppendsAtEnd(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        bb.read(Array<Byte>(2, repeat: 0))
        bb.write("XY".toArray())
        @Expect(bb.length, 8)
        @Expect(bb.position, 2)
        @Expect(strOfC(bb.bytes()), "cdefXY")
    }
}

@Test
class TestByteBufferSetLengthOffsetSemantics {
    @TestCase
    func redSetLengthOffsetUnchangedPerDoc(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        bb.read(Array<Byte>(4, repeat: 0))
        bb.setLength(2)
        @Expect(bb.position, 4)
    }

    @TestCase
    func setLengthClampObserved(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        bb.read(Array<Byte>(4, repeat: 0))
        bb.setLength(2)
        @Expect(bb.position, 2)
        @Expect(bb.length, 2)
        @Expect(bb.remainLength, 0)
    }

    @TestCase
    func setLengthZeroClampsCursor(): Unit {
        let bb = ByteBuffer("abcdef".toArray())
        bb.read(Array<Byte>(4, repeat: 0))
        bb.setLength(0)
        @Expect(bb.position, 0)
        @Expect(bb.length, 0)
    }

    @TestCase
    func setLengthGrowKeepsCursor(): Unit {
        let bb = ByteBuffer("abc".toArray())
        bb.read(Array<Byte>(1, repeat: 0))
        bb.setLength(6)
        @Expect(bb.position, 1)
        @Expect(bb.length, 6)
        @Expect(bb.remainLength, 5)
    }

    @TestCase
    func setLengthNegativeThrowsExact(): Unit {
        let bb = ByteBuffer("abc".toArray())
        var msg = ""
        try {
            bb.setLength(-1)
        } catch (e: IllegalArgumentException) {
            msg = e.message
        }
        @Expect(msg, "Invalid argument 'length': expected a non-negative value, got '-1'.")
    }
}
