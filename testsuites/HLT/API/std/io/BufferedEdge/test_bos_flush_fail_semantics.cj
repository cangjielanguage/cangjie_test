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

class CleanThrowDst31 <: OutputStream {
    var calls = ArrayList<Int64>()
    public func write(buffer: Array<Byte>): Unit {
        calls.add(buffer.size)
        if (calls.size == 1) {
            throw IOException("transient dst I/O error")
        }
    }
    public func flush(): Unit {}
}

func shape31(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW"
    }
}

@Test
class TestBosFlushFailSemantics {
    @TestCase
    func pinBosAutoFlushFailIsDirectThrough(): Unit {
        let d = CleanThrowDst31()
        let b = BufferedOutputStream(d, 3)
        let s1 = shape31 {
            b.write([1, 2, 3])
        }
        let s2 = shape31 {
            b.write([4, 5, 6])
            b.flush()
        }
        @Expect(s1, "THROW")
        @Expect(s2, "NO-THROW")
        @Expect(d.calls.size, 2)
        @Expect(d.calls[0], 3)
        @Expect(d.calls[1], 3)
    }

    @TestCase
    func greenBosExplicitFlushFailRetainsBuffer(): Unit {
        let d = CleanThrowDst31()
        let b = BufferedOutputStream(d, 8)
        let s1 = shape31 {
            b.write([1, 2, 3])
            b.flush()
        }
        let s2 = shape31 {
            b.write([4, 5, 6])
            b.flush()
        }
        @Expect(s1, "THROW")
        @Expect(s2, "NO-THROW")
        @Expect(d.calls.size, 2)
        @Expect(d.calls[0], 3)
        @Expect(d.calls[1], 6)
    }

    @TestCase
    func greenCopyPropagatesDstThrowAndConsumesSrc(): Unit {
        let d = CleanThrowDst31()
        let src = ByteBuffer([9, 8, 7])
        let s = shape31 {
            copy(src, to: d)
        }
        @Expect(s, "THROW")
        @Expect(src.position, 3)
    }

    @TestCase
    func greenSwRetriesWholeBufferAfterOneShotThrow(): Unit {
        let d = CleanThrowDst31()
        let sw = StringWriter(d)
        let s1 = shape31 {
            sw.write("abc")
            sw.flush()
        }
        let s2 = shape31 {
            sw.write("def")
            sw.flush()
        }
        @Expect(s1, "THROW")
        @Expect(s2, "NO-THROW")
        @Expect(d.calls.size, 2)
        @Expect(d.calls[0], 3)
        @Expect(d.calls[1], 6)
    }
}
