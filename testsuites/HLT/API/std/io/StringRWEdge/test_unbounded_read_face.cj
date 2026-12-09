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
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

func bytesEqU2(a: Array<Byte>, b: Array<Byte>): Bool {
    if (a.size != b.size) {
        return false
    }
    for (i in 0..a.size) {
        if (a[i] != b[i]) {
            return false
        }
    }
    true
}

func noNewlineU(n: Int64): ByteBuffer {
    ByteBuffer(Array<Byte>(n, repeat: 97))
}

@Test
class TestUnboundedReadFace {
    @TestCase
    func readlnLinearScalingNoNewline(): Unit {
        let sr = StringReader(noNewlineU(2 * 1048576))
        let t0 = DateTime.now()
        let l = sr.readln()
        let ms = (DateTime.now() - t0).toMilliseconds()
        @Expect(l.getOrThrow().size, 2 * 1048576)
        @Expect(ms < 5000, true)
        println("OBS ub-readln-2m-ms=${ms}")
    }

    @TestCase
    func readUntilLinearScalingNoDelimiter(): Unit {
        let sr = StringReader(noNewlineU(2 * 1048576))
        let t0 = DateTime.now()
        let r = sr.readUntil(r'x')
        let ms = (DateTime.now() - t0).toMilliseconds()
        @Expect(r.getOrThrow().size, 2 * 1048576)
        @Expect(ms < 5000, true)
        println("OBS ub-until-2m-ms=${ms}")
    }

    @TestCase
    func greenReadToEndCorrectOnPartiallyConsumedBis(): Unit {
        var payload = ArrayList<Byte>()
        for (r in 0..300) {
            for (x in "0123456789abcdef".toArray()) {
                payload.add(x)
            }
        }
        let arr = payload.toArray()
        let bis = BufferedInputStream(ByteBuffer(arr), 4096)
        let _ = bis.readByte()
        let _ = bis.readByte()
        let got = readToEnd(bis)
        @Expect(got.size, arr.size - 2)
        @Expect(bytesEqU2(got, arr.slice(2, arr.size - 2)), true)
    }

    @TestCase
    func readUntilOverloadParity(): Unit {
        var ok = true
        for (content in ["ab,cd", "ab,cd,ef", "abcd,", "abcdef", ""]) {
            let a = StringReader(ByteBuffer(content.toArray())).readUntil(r',')
            let b = StringReader(ByteBuffer(content.toArray())).readUntil({x => x == r','})
            if (a == None && b == None) {
                continue
            }
            if (a == None || b == None || a.getOrThrow() != b.getOrThrow()) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func linesSecondPassOnDrainedStream(): Unit {
        let sr = StringReader(ByteBuffer("a\nb\nc".toArray()))
        var first = 0
        for (_ in sr.lines()) {
            first += 1
        }
        var second = 0
        for (_ in sr.lines()) {
            second += 1
        }
        @Expect(first, 3)
        @Expect(second, 0)
    }

    @TestCase
    func clonePreservesCapacity(): Unit {
        let g = ByteBuffer(2048)
        g.write("hello".toArray())
        let gc = g.clone()
        @Expect(gc.capacity, 2048)
        @Expect(gc.length, 5)
    }

    @TestCase
    func byteBufferSingleBytePair(): Unit {
        let h = ByteBuffer()
        h.writeByte(72)
        h.writeByte(73)
        h.seek(SeekPosition.Begin(0))
        @Expect(h.readByte(), Some(72u8))
        @Expect(h.readByte(), Some(73u8))
        @Expect(h.readByte() == None, true)
    }
}
