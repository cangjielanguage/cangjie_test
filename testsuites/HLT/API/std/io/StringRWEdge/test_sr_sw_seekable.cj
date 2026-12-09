/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1

import std.io.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class ResSrcSS <: InputStream & Seekable {
    private let data: ByteBuffer = ByteBuffer("Hello World".toArray())
    public func read(buffer: Array<Byte>): Int64 {
        data.read(buffer)
    }
    public func seek(sp: SeekPosition): Int64 {
        data.seek(sp)
    }
    public prop position: Int64 {
        get() {
            data.position
        }
    }
    public prop remainLength: Int64 {
        get() {
            data.remainLength
        }
    }
    public prop length: Int64 {
        get() {
            data.length
        }
    }
}

func strOfSS(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func strOfW2(b: Array<Byte>): String {
    String.fromUtf8(b)
}

@Test
class TestStringReaderSeekable {
    @TestCase
    func positionByteAccurateAfterRead(): Unit {
        let src = ResSrcSS()
        let sr = StringReader(src)
        let c = sr.read()
        @Expect(c, Some(r'H'))
        @Expect(sr.position, 1)
    }

    @TestCase
    func positionAdvancesByBytesNotRunes(): Unit {
        let sr = StringReader(ByteBuffer("你好".toArray()))
        let _ = sr.read()
        @Expect(sr.position, 3)
    }

    @TestCase
    func lengthAndRemainDelegate(): Unit {
        let src = ResSrcSS()
        let sr = StringReader(src)
        @Expect(sr.length, 11)
        @Expect(sr.remainLength, 11)
        let _ = sr.read()
        @Expect(sr.length, 11)
        @Expect(sr.remainLength, 0)
    }

    @TestCase
    func remainZeroAfterBufferedFill(): Unit {
        let sr = StringReader(ByteBuffer("Hello World".toArray()))
        let _ = sr.read()
        @Expect(sr.remainLength, 0)
    }

    @TestCase
    func seekBeyondEndLegalThenNegativeThrows(): Unit {
        let sr = StringReader(ByteBuffer("Hello World".toArray()))
        let r1 = sr.seek(SeekPosition.Current(11))
        @Expect(r1, 11)
        var msg = ""
        try {
            sr.seek(SeekPosition.Begin(-1))
        } catch (e: IOException) {
            msg = e.message
        }
        @Expect(msg, "Failed to seek: position '-1' is before the beginning of the stream.")
    }

    @TestCase
    func seekBeginThenReadToEnd(): Unit {
        let sr = StringReader(ByteBuffer("Hello World".toArray()))
        sr.seek(SeekPosition.Begin(6))
        @Expect(sr.readToEnd(), "World")
    }

    @TestCase
    func seekIntoMidRuneThenReadThrowsCfe(): Unit {
        let sr = StringReader(ByteBuffer("你好".toArray()))
        let _ = sr.read() // consumes 你 (3 bytes)
        sr.seek(SeekPosition.Begin(1)) // lands inside the consumed rune
        var shape = "NO-THROW"
        try {
            let _ = sr.read()
        } catch (e: ContentFormatException) {
            shape = "CFE"
        }
        @Expect(shape, "CFE")
    }
}

@Test
class TestStringWriterSeekable {
    @TestCase
    func seekCurrentReturnsUnderlyingPos(): Unit {
        let out = ByteBuffer()
        out.write("Hello World".toArray())
        let sw = StringWriter(out)
        let r = sw.seek(SeekPosition.Current(11))
        @Expect(r, 11)
    }

    @TestCase
    func seekNegativeThrowsExact(): Unit {
        let out = ByteBuffer()
        out.write("Hello World".toArray())
        let sw = StringWriter(out)
        var msg = ""
        try {
            sw.seek(SeekPosition.Begin(-1))
        } catch (e: IOException) {
            msg = e.message
        }
        @Expect(msg, "Failed to seek: position '-1' is before the beginning of the stream.")
    }

    @TestCase
    func writeAfterSeekAppendsAtEnd(): Unit {
        let out = ByteBuffer()
        out.write("abcdef".toArray())
        let sw = StringWriter(out)
        sw.seek(SeekPosition.Begin(2))
        sw.write("XY")
        sw.flush()
        let data = strOfW2(out.bytes())
        @Expect(data, "cdefXY")
        @Expect(out.length, 8)
    }

    @TestCase
    func lengthThroughWrapper(): Unit {
        let out = ByteBuffer()
        out.write("Hello World".toArray())
        let sw = StringWriter(out)
        sw.seek(SeekPosition.Current(11))
        sw.write("!!")
        sw.flush()
        @Expect(sw.length, 13)
    }

    @TestCase
    func seekBeginThenWriteAppendsViaUnderlying(): Unit {
        let out = ByteBuffer()
        out.write("abcdef".toArray())
        let sw = StringWriter(out)
        sw.seek(SeekPosition.Begin(2))
        sw.write("XY")
        sw.flush()
        @Expect(strOfW2(readToEnd(out)), "cdefXY")
        @Expect(out.length, 8)
    }
}
