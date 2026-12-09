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

func strOfSp(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func bytesEqSp(a: Array<Byte>, b: Array<Byte>): Bool {
    if (a.size != b.size) {
        return false
    }
    for (i in 0..a.size) {
        if (a[i] != b[i]) {
            return false
        }
    }
    return true
}

func fullReadSp(bb: ByteBuffer, k: Int64): Array<Byte> {
    let _ = bb.seek(SeekPosition.Begin(0))
    let buf = Array<Byte>(k, repeat: 0)
    var got = 0
    while (got < k) {
        let n = bb.read(buf.slice(got, k - got))
        if (n == 0) {
            break
        }
        got += n
    }
    buf.slice(0, got)
}

func mkBaseSp(): ByteBuffer {
    let bb = ByteBuffer()
    bb.reserve(16)
    bb.write("ABCD".toArray())
    bb.seek(SeekPosition.Begin(2))
    bb
}

func cloneFullContent(c: ByteBuffer): Array<Byte> {
    let _ = c.seek(SeekPosition.Begin(0))
    readToEnd(c)
}

@Test
class TestByteBufferSnapshotPurity {
    @TestCase
    func pinShrinkZeroFillsInvalidatesViewPerDoc(): Unit {
        let bb = ByteBuffer("EFGH".toArray())
        let snap = bb.bytes()
        bb.setLength(2)
        @Assert(snap.size == 4)
        @Expect(snap[0], 69)
        @Expect(snap[1], 70)
        @Expect(snap[2], 0)
        @Expect(snap[3], 0)
    }

    @TestCase
    func growZeroFillsAndKeepsPrefix(): Unit {
        let bb = ByteBuffer("ABCD".toArray())
        bb.setLength(6)
        let full = fullReadSp(bb, bb.length)
        @Assert(full.size == 6)
        @Expect(strOfSp(full.slice(0, 4)), "ABCD")
        @Expect(full[4], 0)
        @Expect(full[5], 0)
    }

    @TestCase
    func growKeepsPosition(): Unit {
        let bb = ByteBuffer("ABCD".toArray())
        let before = bb.position
        bb.setLength(6)
        @Expect(bb.position, before)
    }

    @TestCase
    func growMidCursorPrefixAndZeros(): Unit {
        let bb = ByteBuffer("ABCD".toArray())
        let _ = bb.read(Array<Byte>(2, repeat: 0))
        bb.setLength(8)
        @Expect(bb.position, 2)
        let full = fullReadSp(bb, bb.length)
        @Assert(full.size == 8)
        @Expect(strOfSp(full.slice(0, 4)), "ABCD")
        @Expect(full[4], 0)
        @Expect(full[7], 0)
    }

    @TestCase
    func shrinkKeepsPrefix(): Unit {
        let bb = ByteBuffer("ABCDEFGH".toArray())
        let _ = bb.read(Array<Byte>(3, repeat: 0))
        bb.setLength(5)
        let full = fullReadSp(bb, bb.length)
        @Expect(strOfSp(full), "ABCDE")
    }

    @TestCase
    func cycleChainPrefixPreserved(): Unit {
        let bb = ByteBuffer("0123456789".toArray())
        bb.setLength(4)
        bb.setLength(9)
        bb.setLength(2)
        bb.setLength(7)
        let full = fullReadSp(bb, bb.length)
        @Assert(full.size == 7)
        @Expect(strOfSp(full.slice(0, 2)), "01")
        @Expect(full[2], 0)
        @Expect(full[6], 0)
    }

    @TestCase
    func growToSameLenNoop(): Unit {
        let bb = ByteBuffer("WXYZ".toArray())
        let _ = bb.read(Array<Byte>(1, repeat: 0))
        let lenBefore = bb.length
        let posBefore = bb.position
        bb.setLength(4)
        @Expect(bb.length, lenBefore)
        @Expect(bb.position, posBefore)
        let full = fullReadSp(bb, bb.length)
        @Expect(strOfSp(full), "WXYZ")
    }

    @TestCase
    func negativeLengthThrowsAndNoCorrupt(): Unit {
        let bb = ByteBuffer("KEEP".toArray())
        var threw = false
        try {
            bb.setLength(-1)
        } catch (e: IllegalArgumentException) {
            threw = true
        }
        @Expect(threw, true)
        @Assert(strOfSp(bb.bytes()) == "KEEP" && bb.length == 4)
    }

    @TestCase
    func cloneDivergenceIndependence(): Unit {
        let b2 = mkBaseSp()
        let c2 = b2.clone()
        b2.write("0123456789ABCDEF0123456789".toArray())
        @Assert(strOfSp(cloneFullContent(c2)) == "ABCD")

        let b3 = mkBaseSp()
        let c3 = b3.clone()
        b3.clear()
        @Assert(strOfSp(cloneFullContent(c3)) == "ABCD")

        let b4 = mkBaseSp()
        let c4 = b4.clone()
        b4.setLength(1)
        b4.setLength(30)
        @Assert(strOfSp(cloneFullContent(c4)) == "ABCD")

        let b5 = mkBaseSp()
        let c5 = b5.clone()
        let _ = b5.seek(SeekPosition.Begin(0))
        let _ = b5.readByte()
        @Assert(strOfSp(cloneFullContent(c5)) == "ABCD")

        let b6 = mkBaseSp()
        let c6 = b6.clone()
        b6.reserve(64)
        @Assert(strOfSp(cloneFullContent(c6)) == "ABCD")
    }

    @TestCase
    func cloneMutationLeavesBaseIntact(): Unit {
        let b7 = mkBaseSp()
        let c7 = b7.clone()
        c7.clear()
        c7.write("ZZZZ".toArray())
        let baseFull = fullReadSp(b7, b7.length)
        @Assert(strOfSp(baseFull) == "ABCD" && b7.length == 4)
    }

    @TestCase
    func readToEndReturnedArrayPurity(): Unit {
        let bb = mkBaseSp()
        let _ = bb.seek(SeekPosition.Begin(0))
        let arr = readToEnd(bb)
        bb.write("EF".toArray())
        @Assert(bytesEqSp(arr, "ABCD".toArray()))

        let bb2 = ByteBuffer("GHIJ".toArray())
        let arr2 = readToEnd(bb2)
        bb2.clear()
        bb2.write("9999".toArray())
        @Assert(bytesEqSp(arr2, "GHIJ".toArray()))

        let bb3 = ByteBuffer("KLMN".toArray())
        let arr3 = readToEnd(bb3)
        bb3.write("0123456789ABCDEF0123456789ABCDEF".toArray())
        @Assert(bytesEqSp(arr3, "KLMN".toArray()))

        let bb4 = ByteBuffer("PQ".toArray())
        let _ = bb4.readByte()
        let arr4 = readToEnd(bb4)
        @Assert(arr4.size == 1 && arr4[0] == 81)
    }

    @TestCase
    func stringSnapshotPurity(): Unit {
        let sink = ByteBuffer()
        let sw = StringWriter(sink)
        sw.write("AB")
        sw.flush()
        let s1 = String.fromUtf8(sink.bytes())
        sw.write("CD")
        sw.flush()
        let s2 = String.fromUtf8(sink.bytes())
        @Assert(s1 == "AB" && s2 == "ABCD")

        let bb = ByteBuffer("ABCD".toArray())
        let rs1 = readString(bb)
        let _ = bb.seek(SeekPosition.Begin(0))
        bb.write("EF".toArray())
        let rs2 = readString(bb)
        @Assert(rs1 == "ABCD" && rs2 == "ABCDEF")
    }
}
