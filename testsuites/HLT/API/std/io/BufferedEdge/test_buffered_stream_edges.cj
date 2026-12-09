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

func kindOfB(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return e.toString()
    }
}

@Test
class TestBufferedInputStreamSeek {
    @TestCase
    func redSeekPastEndReadShouldReturnZero(): Unit {
        let bis = BufferedInputStream(ByteBuffer("abc".toArray()))
        bis.seek(SeekPosition.Current(11))
        var n = -1
        var threw = ""
        try {
            n = bis.read(Array<Byte>(4, repeat: 0))
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(n, 0)
        @Expect(threw, "")
    }

    @TestCase
    func seekClearsStaleBuffer(): Unit {
        let bis = BufferedInputStream(ByteBuffer("Hello World".toArray()), 4)
        bis.read(Array<Byte>(2, repeat: 0))
        bis.seek(SeekPosition.Begin(0))
        var acc = ArrayList<Byte>()
        while (true) {
            let b = Array<Byte>(8, repeat: 0)
            let k = bis.read(b)
            if (k == 0) {
                break
            }
            for (i in 0..k) {
                acc.add(b[i])
            }
        }
        @Expect(strOfB(acc.toArray()), "Hello World")
    }

    @TestCase
    func seekNegativeThrowsExactMessage(): Unit {
        let bis = BufferedInputStream(ByteBuffer("abc".toArray()))
        var msg = ""
        try {
            bis.seek(SeekPosition.Begin(-1))
        } catch (e: IOException) {
            msg = e.message
        }
        @Expect(msg, "Failed to seek: position '-1' is before the beginning of the stream.")
    }

    @TestCase
    func lengthDelegatesToUnderlying(): Unit {
        let bis = BufferedInputStream(ByteBuffer("Hello World".toArray()))
        @Expect(bis.length, 11)
    }

    @TestCase
    func seekBeginRepositionsAndReadsFromOffset(): Unit {
        let bis = BufferedInputStream(ByteBuffer("abcdefgh".toArray()), 8)
        bis.read(Array<Byte>(2, repeat: 0))
        bis.seek(SeekPosition.Begin(4))
        let b = Array<Byte>(2, repeat: 0)
        let k = bis.read(b)
        @Expect(k, 2)
        @Expect(strOfB(b), "ef")
    }

    @TestCase
    func redSeekCurrentShouldUseLogicalPosition(): Unit {
        let bis = BufferedInputStream(ByteBuffer("abcdefgh".toArray()), 8)
        bis.read(Array<Byte>(2, repeat: 0))
        @Expect(bis.position, 2)
        let ret = bis.seek(SeekPosition.Current(2))
        @Expect(ret, 4)
        let b = Array<Byte>(2, repeat: 0)
        var k = -1
        var threw = ""
        try {
            k = bis.read(b)
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw, "")
        @Expect(k, 2)
        @Expect(strOfB(b), "ef")
    }
}

@Test
class TestBufferedInitEdges {
    @TestCase
    func capacityZeroThrowsExactMessage(): Unit {
        var msg = ""
        try {
            let _ = BufferedInputStream(ByteBuffer(), 0)
        } catch (e: IllegalArgumentException) {
            msg = e.message
        }
        @Expect(msg, "Invalid argument 'capacity': expected a positive value, got '0'.")
    }

    @TestCase
    func capacityNegativeThrowsExactMessage(): Unit {
        var msg = ""
        try {
            let _ = BufferedInputStream(ByteBuffer(), -1024)
        } catch (e: IllegalArgumentException) {
            msg = e.message
        }
        @Expect(msg, "Invalid argument 'capacity': expected a positive value, got '-1024'.")
    }

    @TestCase
    func emptyUserBufferThrowsExactMessage(): Unit {
        var msg = ""
        try {
            let _ = BufferedInputStream(ByteBuffer(), Array<Byte>())
        } catch (e: IllegalArgumentException) {
            msg = e.message
        }
        @Expect(msg, "Invalid argument 'buffer': buffer size is 0.")
    }

    @TestCase
    func emptyReadBufferThrowsExactMessage(): Unit {
        let bis = BufferedInputStream(ByteBuffer("abc".toArray()))
        var msg = ""
        try {
            let _ = bis.read(Array<Byte>())
        } catch (e: IllegalArgumentException) {
            msg = e.message
        }
        @Expect(msg, "Invalid argument 'buffer': buffer size is 0.")
    }
}

@Test
class TestBufferedOutputStreamSemantics {
    @TestCase
    func smallWriteBufferedUntilFlush(): Unit {
        let out = ByteBuffer()
        let bos = BufferedOutputStream(out, 4)
        bos.write("OK".toArray())
        @Expect(out.bytes().size, 0)
        bos.flush()
        @Expect(strOfB(readToEnd(out)), "OK")
    }

    @TestCase
    func bigWriteFlushesThroughImmediately(): Unit {
        let out = ByteBuffer()
        let bos = BufferedOutputStream(out, 4)
        bos.write("abcdef".toArray())
        @Expect(out.bytes().size, 6)
        bos.flush()
        @Expect(out.bytes().size, 6)
    }

    @TestCase
    func writeByteAccumulatesThenFlush(): Unit {
        let out = ByteBuffer()
        let bos = BufferedOutputStream(out, 3)
        for (b in "Hello".toArray()) {
            bos.writeByte(b)
        }
        bos.flush()
        @Expect(strOfB(readToEnd(out)), "Hello")
    }

    @TestCase
    func flushRetainsPendingOnUnderlyingThrowThenRetry(): Unit {
        let tw = FailOnceWriter()
        let bos = BufferedOutputStream(tw, 64)
        bos.write("PENDING".toArray())
        var firstFlush = "NO-THROW"
        try {
            bos.flush()
        } catch (e: Exception) {
            firstFlush = e.toString()
        }
        @Expect(firstFlush.startsWith("IOException"), true)
        var retry = "NO-THROW"
        try {
            bos.flush()
        } catch (e: Exception) {
            retry = e.toString()
        }
        @Expect(retry, "NO-THROW")
        @Expect(tw.delivered.size, 7)
    }

    @TestCase
    func resetFlushesPendingToOldStream(): Unit {
        let old = ByteBuffer()
        let new = ByteBuffer()
        let bos = BufferedOutputStream(old, 64)
        bos.write("PENDING".toArray())
        bos.reset(new)
        @Expect(strOfB(old.bytes()), "PENDING")
        @Expect(new.bytes().size, 0)
    }

    @TestCase
    func resetThenWriteLandsInNewStream(): Unit {
        let old = ByteBuffer()
        let new = ByteBuffer()
        let bos = BufferedOutputStream(old, 64)
        bos.write("PENDING".toArray())
        bos.reset(new)
        bos.write("CD".toArray())
        bos.flush()
        @Expect(strOfB(readToEnd(new)), "CD")
        @Expect(strOfB(old.bytes()), "PENDING")
    }
}

class FailOnceWriter <: OutputStream {
    public var calls: Int64 = 0
    public var delivered: Array<Byte> = Array<Byte>()
    public func write(buffer: Array<Byte>): Unit {
        calls += 1
        if (calls == 1) {
            throw IOException("w-boom")
        }
        var acc = ArrayList<Byte>()
        for (x in delivered) {
            acc.add(x)
        }
        for (x in buffer) {
            acc.add(x)
        }
        delivered = acc.toArray()
    }
    public func flush(): Unit {}
}
