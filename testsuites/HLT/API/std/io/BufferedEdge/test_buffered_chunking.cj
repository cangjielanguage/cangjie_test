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

func strOfE(b: Array<Byte>): String {
    String.fromUtf8(b)
}

class CountingSource <: InputStream {
    let src: ByteBuffer
    public var calls: Int64 = 0
    public var served: Int64 = 0
    public var callSizes: ArrayList<Int64>
    init(src: ByteBuffer) {
        this.src = src
        this.callSizes = ArrayList<Int64>()
    }
    public func read(buffer: Array<Byte>): Int64 {
        calls += 1
        let n = src.read(buffer)
        served += n
        callSizes.add(n)
        n
    }
}

class CountingWriter <: OutputStream {
    public var calls: Int64 = 0
    public var sizes: ArrayList<Int64>
    public var data: ArrayList<Byte>
    init() {
        this.sizes = ArrayList<Int64>()
        this.data = ArrayList<Byte>()
    }
    public func write(buffer: Array<Byte>): Unit {
        calls += 1
        sizes.add(buffer.size)
        for (x in buffer) {
            data.add(x)
        }
    }
    public func flush(): Unit {}
}

func bytesEqE(a: Array<Byte>, b: Array<Byte>): Bool {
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

func lcgBytesE(n: Int64, seed: Int64): Array<Byte> {
    let a = Array<Byte>(n, repeat: 0)
    var s = seed
    for (i in 0..n) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        a[i] = UInt8(s & 0xFF)
    }
    a
}

@Test
class TestBufferedChunkingStrategy {
    @TestCase
    func readLargerThanCapacityFillsInChunks(): Unit {
        let cs = CountingSource(ByteBuffer("abcdefghijklmnop".toArray()))
        let bis = BufferedInputStream(cs, 4)
        let n = bis.read(Array<Byte>(8, repeat: 0))
        @Expect(n, 8)
        @Expect(cs.calls, 2)
        @Expect(cs.served, 8)
        @Expect(cs.callSizes.toArray(), [4, 4])
    }

    @TestCase
    func readByteFillsFullCapacityEagerly(): Unit {
        let cs = CountingSource(ByteBuffer("abcdefghijklmnop".toArray()))
        let bis = BufferedInputStream(cs, 4)
        let _ = bis.readByte()
        @Expect(cs.calls, 1)
        @Expect(cs.served, 4)
    }

    @TestCase
    func fourReadBytesShareOneFill(): Unit {
        let cs = CountingSource(ByteBuffer("abcdefghijklmnop".toArray()))
        let bis = BufferedInputStream(cs, 4)
        for (_ in 0..4) {
            let _ = bis.readByte()
        }
        @Expect(cs.calls, 1)
    }

    @TestCase
    func bosBigWritePassesThroughUnsplit(): Unit {
        let cw = CountingWriter()
        let bos = BufferedOutputStream(cw, 4)
        bos.write("abcdef".toArray())
        @Expect(cw.calls, 1)
        @Expect(cw.sizes.toArray(), [6])
        bos.flush()
    }

    @TestCase
    func bosFlushThroughShape(): Unit {
        let cw = CountingWriter()
        let bos = BufferedOutputStream(cw, 4)
        bos.write("abcde".toArray())
        bos.write("fgh".toArray())
        bos.write("ij".toArray())
        bos.flush()
        @Expect(cw.calls, 3)
        @Expect(cw.sizes.toArray(), [5, 3, 2])
        @Expect(strOfE(cw.data.toArray()), "abcdefghij")
    }

    @TestCase
    func bisDrains100KThroughCap4Integrity(): Unit {
        let big = lcgBytesE(102400, 7)
        let cs = CountingSource(ByteBuffer(big))
        let bis = BufferedInputStream(cs, 4)
        var acc = ArrayList<Byte>()
        while (true) {
            let b = Array<Byte>(8192, repeat: 0)
            let k = bis.read(b)
            if (k == 0) {
                break
            }
            for (i in 0..k) {
                acc.add(b[i])
            }
        }
        @Expect(bytesEqE(acc.toArray(), big), true)
        @Expect(cs.served, 102400)
    }

    @TestCase
    func bos100KThroughCap4Integrity(): Unit {
        let big = lcgBytesE(102400, 11)
        let cw = CountingWriter()
        let bos = BufferedOutputStream(cw, 4)
        for (i in 0..102400) {
            bos.writeByte(big[i])
        }
        bos.flush()
        @Expect(bytesEqE(cw.data.toArray(), big), true)
    }
}
