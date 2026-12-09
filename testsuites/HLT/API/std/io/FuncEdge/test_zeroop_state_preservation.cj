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

func strOfZ(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func drainStrZ(s: ByteBuffer): String {
    try {
        return readString(s)
    } catch (e: Exception) {
        return "THROW|${e.message}"
    }
}

@Test
class TestZeroOpStatePreservation {
    @TestCase
    func bbReadEmptyStatePreserved(): Unit {
        let bb = ByteBuffer("ABCD".toArray())
        try {
            let _ = bb.read(Array<Byte>())
        } catch (e: Exception) {
        }
        @Expect(bb.readByte(), Some(UInt8(65)))
    }

    @TestCase
    func bbWriteEmptyStatePreserved(): Unit {
        let bb = ByteBuffer("AB".toArray())
        let before = bb.length
        try {
            bb.write(Array<Byte>())
        } catch (e: Exception) {
        }
        @Expect(bb.length, before)
        bb.write("C".toArray())
        @Expect(drainStrZ(bb), "ABC")
    }

    @TestCase
    func bisReadEmptyStatePreserved(): Unit {
        let bis = BufferedInputStream(ByteBuffer("XYZ".toArray()), 2)
        try {
            let _ = bis.read(Array<Byte>())
        } catch (e: Exception) {
        }
        @Expect(bis.readByte(), Some(UInt8(88)))
    }

    @TestCase
    func bosWriteEmptyStatePreserved(): Unit {
        let sink = ByteBuffer()
        let bos = BufferedOutputStream(sink, 4)
        try {
            bos.write(Array<Byte>())
        } catch (e: Exception) {
        }
        bos.write("Q".toArray())
        bos.flush()
        @Expect(strOfZ(readToEnd(sink)), "Q")
    }

    @TestCase
    func multiWriteEmptyStatePreserved(): Unit {
        let t1 = ByteBuffer()
        let t2 = ByteBuffer()
        let multi = MultiOutputStream([t1, t2])
        try {
            multi.write(Array<Byte>())
        } catch (e: Exception) {
        }
        multi.write("V".toArray())
        multi.flush()
        @Expect(strOfZ(readToEnd(t1)), "V")
        @Expect(strOfZ(readToEnd(t2)), "V")
    }

    @TestCase
    func swWriteEmptyStatePreserved(): Unit {
        let sink = ByteBuffer()
        let sw = StringWriter(sink)
        try {
            sw.write("")
        } catch (e: Exception) {
        }
        sw.write("W")
        sw.flush()
        @Expect(strOfZ(readToEnd(sink)), "W")
    }

    @TestCase
    func srEmptyStreamNoThrow(): Unit {
        let sr = StringReader(ByteBuffer(Array<Byte>()))
        var ok = true
        try {
            let r1 = sr.read()
            let l1 = sr.readln()
            @Assert(r1 == None && l1 == None)
        } catch (e: Exception) {
            ok = false
        }
        @Expect(ok, true)
    }
}
