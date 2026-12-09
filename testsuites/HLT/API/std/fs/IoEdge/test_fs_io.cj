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

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func drain(tag: String, back: ByteBuffer): Int64 {
    let _ = back.seek(SeekPosition.Begin(0))
    let b = Array<UInt8>(64, repeat: 0)
    let got = back.read(b)
    var acc = 0
    for (i in 0..got) { acc += Int64(b[i]) }
    return got
}

@Test
class TestFsIo {
    @TestCase
    func byteBufferReadContract(): Unit {
        let n = ByteBuffer(100)
        n.write([1, 2, 3, 4, 5])
        let buf = Array<UInt8>(10, repeat: 0)
        let n1 = n.read(buf)
        let n2 = n.read(buf)
        @Expect(n1, 5)
        @Expect(n2, 0)
        @Expect(buf[0], 1)
        @Expect(buf[4], 5)
    }

    @TestCase
    func negativeSeekRefused(): Unit {
        let n = ByteBuffer(10)
        n.write([1, 2])
        let r = probeUnit { => n.seek(SeekPosition.Begin(-1)) }
        @Expect(r.contains("IOException"), true)
        @Expect(r.contains("before the beginning"), true)
    }

    @TestCase
    func chainedStreamShortReadSemantics(): Unit {
        let c1 = ByteBuffer(10)
        c1.write([1, 2])
        let c2 = ByteBuffer(10)
        let c3 = ByteBuffer(10)
        c3.write([3])
        let ch = ChainedInputStream([c1, c2, c3])
        let b = Array<UInt8>(10, repeat: 0)
        let r1 = ch.read(b)
        @Expect(r1, 2)
        @Expect(b[0], 1)
        @Expect(b[1], 2)
        let r2 = ch.read(b)
        let r3 = ch.read(b)
        @Expect(r2, 1)
        @Expect(r3, 0)
    }

    @TestCase
    func readlnInvalidUtf8ThrowsContentFormat(): Unit {
        let bad = ByteBuffer(100)
        bad.write([0x48, 0xC3, 0x28, 0x41, 10, 65])
        let sr = StringReader(bad)
        let r = probeUnit { => sr.readln() }
        @Expect(r.contains("ContentFormatException"), true)
    }

    @TestCase
    func bufferedFullBufferWriteKeepsAllBytes(): Unit {
        let back = ByteBuffer(20)
        let out = BufferedOutputStream(back, 2)
        for (i in 1..=5) { out.write([UInt8(i)]) }
        let r = probeUnit { => out.flush() }
        let got = drain("x26", back)
        @Expect(r, "NO-THROW")
        @Expect(got, 5)
    }

    @TestCase
    func byteBufferReadU8HonorsArgument(): Unit {
        let n = ByteBuffer(10)
        n.write([10, 20, 30])
        let r1 = n.read(UInt8(99))
        let pos1 = n.position
        let r2 = n.read(UInt8(0))
        let pos2 = n.position
        @Expect(r1, 1)
        @Expect(r2, 1)
        @Expect(pos1, 1)
        @Expect(pos2, 2)
        @Expect(pos2 - pos1, 0)
    }
}
