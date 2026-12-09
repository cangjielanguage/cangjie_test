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

class CountSrc17b <: InputStream {
    let data: Array<Byte>
    var pos: Int64 = 0
    var calls = ArrayList<Int64>()
    init(data: Array<Byte>) {
        this.data = data
    }
    public func read(buffer: Array<Byte>): Int64 {
        var take = data.size - pos
        if (take > buffer.size) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        calls.add(take)
        return take
    }
}

class CountDst17b <: OutputStream {
    var content = ArrayList<Byte>()
    var calls = ArrayList<Int64>()
    public func write(buffer: Array<Byte>): Unit {
        calls.add(buffer.size)
        for (b in buffer) {
            content.add(b)
        }
    }
    public func flush(): Unit {}
}

func callsStr17b(a: ArrayList<Int64>): String {
    var sb = ""
    for (c in a) {
        sb += "${c},"
    }
    "[${sb}]"
}

func contentStr17b(a: ArrayList<Byte>): String {
    var sb = ""
    for (b in a) {
        sb += "${b},"
    }
    "[${sb}]"
}

class CleanThrowDst17b <: OutputStream {
    var calls = ArrayList<Int64>()
    public func write(buffer: Array<Byte>): Unit {
        calls.add(buffer.size)
        if (calls.size == 2) {
            throw IOException("transient dst error")
        }
    }
    public func flush(): Unit {}
}

func shape17b(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW"
    }
}

@Test
class TestCopyPatternAndF16Pins {
    @TestCase
    func copyChunkPattern10k(): Unit {
        var payload = ArrayList<Byte>()
        for (i in 0..10240) {
            payload.add(UInt8(i % 251))
        }
        let src = CountSrc17b(payload.toArray())
        let dst = ByteBuffer()
        let n = copy(src, to: dst)
        @Expect(n, 10240)
        @Expect(callsStr17b(src.calls), "[4096,4096,2048,0,]")
    }

    @TestCase
    func copyTrailingEofProbeCall(): Unit {
        let src = CountSrc17b([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13])
        let dst = ByteBuffer()
        let n = copy(src, to: dst)
        @Expect(n, 13)
        @Expect(callsStr17b(src.calls), "[13,0,]")
    }

    @TestCase
    func copyDstWriteMirrorsReadChunks(): Unit {
        var payload = ArrayList<Byte>()
        for (i in 0..10240) {
            payload.add(UInt8(i % 251))
        }
        let dst = CountDst17b()
        let n = copy(CountSrc17b(payload.toArray()), to: dst)
        @Expect(n, 10240)
        @Expect(callsStr17b(dst.calls), "[4096,4096,2048,]")
    }

    @TestCase
    func copyDstThrowPartialDeliveryPropagates(): Unit {
        var payload = ArrayList<Byte>()
        for (i in 0..6144) {
            payload.add(UInt8(i % 251))
        }
        let src = CountSrc17b(payload.toArray())
        let dst = CountDst17b()
        let thrower = CleanThrowDst17b()
        let s = shape17b {
            let _ = copy(src, to: thrower)
        }
        @Expect(s, "THROW")
        @Expect(src.pos, 6144)
        @Expect(callsStr17b(thrower.calls), "[4096,2048,]")
        @Expect(dst.content.size, 0)
    }

    @TestCase
    func float16ExhaustiveWritePassthrough(): Unit {
        var bad = 0
        var i: UInt16 = 0
        while (true) {
            let v = Float16.fromBits(i)
            let bb = ByteBuffer()
            let sw = StringWriter(bb)
            sw.write(v)
            sw.flush()
            let out = readToEnd(bb)
            if (String.fromUtf8(out) != v.toString()) {
                bad += 1
            }
            if (i == 65535) {
                break
            }
            i += 1
        }
        @Expect(bad, 0)
    }
}
