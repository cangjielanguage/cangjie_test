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

func strOfB(b: Array<Byte>): String {
    String.fromUtf8(b)
}

class ThrowingReader <: InputStream {
    let total: Int64
    let throwAtCall: Int64
    public var calls: Int64 = 0
    public var served: Int64 = 0
    init(total: Int64, throwAtCall: Int64) {
        this.total = total
        this.throwAtCall = throwAtCall
    }
    public func read(buffer: Array<Byte>): Int64 {
        calls += 1
        if (calls == throwAtCall) {
            throw IOException("r-boom")
        }
        if (served >= total) {
            return 0
        }
        let take = 1
        for (i in 0..take) {
            buffer[i] = UInt8(65 + served + i)
        }
        served += take
        take
    }
}

class ThrowingWriter <: OutputStream {
    let throwAtCall: Int64
    public var calls: Int64 = 0
    init(throwAtCall: Int64) {
        this.throwAtCall = throwAtCall
    }
    public func write(buffer: Array<Byte>): Unit {
        calls += 1
        if (calls == throwAtCall) {
            throw IOException("w-boom")
        }
    }
    public func flush(): Unit {}
}

class ThrowOnce <: InputStream {
    public var thrown: Bool = false
    public func read(buffer: Array<Byte>): Int64 {
        if (!thrown) {
            thrown = true
            throw IOException("once")
        }
        let d = "ok".toArray()
        let k = if (d.size < buffer.size) { d.size } else { buffer.size }
        for (i in 0..k) {
            buffer[i] = d[i]
        }
        k
    }
}

@Test
class TestCopyInjection {
    @TestCase
    func copySourceThrowPartialWriteThenPropagates(): Unit {
        let dst = ByteBuffer()
        let tr = ThrowingReader(10, 4)
        var threw = false
        try {
            let _ = copy(tr, to: dst)
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(tr.served, 3)
        let got = dst.bytes()
        var ok = got.size == 3 && got[0] == 65 && got[1] == 66 && got[2] == 67
        @Expect(ok, true)
    }

    @TestCase
    func copyTargetThrowConsumesSourceChunk(): Unit {
        let src = ByteBuffer("abcd".toArray())
        let tw = ThrowingWriter(1)
        var threw = false
        try {
            let _ = copy(src, to: tw)
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(src.position, 4)
    }
}

@Test
class TestChainedInjection {
    @TestCase
    func redChainBoundaryThrowShouldPropagateImmediately(): Unit {
        let ch = ChainedInputStream([
            ByteBuffer("a".toArray()), ThrowingReader(5, 1), ByteBuffer("c".toArray())
        ])
        let buf = Array<Byte>(10, repeat: 0)
        var threw = ""
        try {
            let _ = ch.read(buf)
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw.startsWith("IOException"), true)
    }

    @TestCase
    func chainFirstSourceThrowPropagatesAndStreamRecovers(): Unit {
        let ch = ChainedInputStream([ThrowingReader(5, 1)])
        let buf = Array<Byte>(4, repeat: 0)
        var firstThrow = ""
        try {
            let _ = ch.read(buf)
        } catch (e: Exception) {
            firstThrow = e.toString()
        }
        @Expect(firstThrow.startsWith("IOException"), true)
        var second = -1
        var secondThrow = ""
        try {
            second = ch.read(buf)
        } catch (e: Exception) {
            secondThrow = e.toString()
        }
        @Expect(secondThrow, "")
        @Expect(second, 1)
        @Expect(buf[0], 65)
    }

    @TestCase
    func redChainReadShouldFillAcrossStreams(): Unit {
        let ch = ChainedInputStream([ByteBuffer("ab".toArray()), ByteBuffer("cd".toArray())])
        let buf = Array<Byte>(10, repeat: 0)
        @Expect(ch.read(buf), 4)
        @Expect(strOfB(buf.slice(0, 4)), "abcd")
        @Expect(ch.read(buf), 0)
    }

    @TestCase
    func chainEmptyMiddleStreamNoStall(): Unit {
        let ch = ChainedInputStream([
            ByteBuffer("a".toArray()), ByteBuffer(Array<Byte>()), ByteBuffer("b".toArray())
        ])
        var acc = ArrayList<Byte>()
        while (true) {
            let b = Array<Byte>(8, repeat: 0)
            let k = ch.read(b)
            if (k == 0) {
                break
            }
            for (i in 0..k) {
                acc.add(b[i])
            }
        }
        @Expect(strOfB(acc.toArray()), "ab")
    }
}

@Test
class TestMultiAndBufferedInjection {
    @TestCase
    func multiMiddleTargetThrowPartialWriteThenPropagates(): Unit {
        let t1 = ByteBuffer()
        let t3 = ByteBuffer()
        let multi = MultiOutputStream([t1, ThrowingWriter(1), t3])
        var threw = false
        try {
            multi.write("xyz".toArray())
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, true)
        @Expect(strOfB(t1.bytes()), "xyz")
        @Expect(t3.bytes().size, 0)
    }

    @TestCase
    func streamReusableAfterCaughtThrow(): Unit {
        let bis = BufferedInputStream(ThrowOnce(), 4)
        var firstThrow = ""
        try {
            let _ = bis.readByte()
        } catch (e: Exception) {
            firstThrow = e.toString()
        }
        @Expect(firstThrow.startsWith("IOException"), true)
        let b = bis.readByte()
        var ok = false
        if (let Some(v) <- b) {
            ok = v == 111
        }
        @Expect(ok, true)
    }
}
