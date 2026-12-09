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
import std.unittest.*
import std.unittest.testmacro.*

func strOfB(b: Array<Byte>): String {
    String.fromUtf8(b)
}

class ResIn <: InputStream & Resource {
    private var closed: Bool = false
    private let data: ByteBuffer = ByteBuffer("Hello World".toArray())
    public func read(buffer: Array<Byte>): Int64 {
        if (closed) {
            return 0
        }
        data.read(buffer)
    }
    public func isClosed(): Bool {
        closed
    }
    public func close(): Unit {
        closed = true
    }
}

class ResOut <: OutputStream & Resource {
    private var closed: Bool = false
    public var sink: ByteBuffer = ByteBuffer()
    public func write(buffer: Array<Byte>): Unit {
        if (closed) {
            return
        }
        sink.write(buffer)
    }
    public func isClosed(): Bool {
        closed
    }
    public func close(): Unit {
        closed = true
    }
}

@Test
class TestTryWithResources {
    @TestCase
    func bufferedInputStreamAutoClose(): Unit {
        let ts = ResIn()
        let bis = BufferedInputStream(ts)
        try (r = bis) {
            let data = Array<Byte>(11, repeat: 0)
            let n = r.read(data)
            @Expect(n, 11)
            @Expect(strOfB(data), "Hello World")
            @Expect(r.isClosed(), false)
        }
        @Expect(bis.isClosed(), true)
        @Expect(ts.isClosed(), true)
    }

    @TestCase
    func bufferedOutputStreamAutoClose(): Unit {
        let tos = ResOut()
        let bos = BufferedOutputStream(tos)
        try (r = bos) {
            r.write("data".toArray())
            r.flush()
        }
        @Expect(bos.isClosed(), true)
        @Expect(tos.isClosed(), true)
        @Expect(strOfB(readToEnd(tos.sink)), "data")
    }

    @TestCase
    func stringReaderAutoClosePropagatesToSource(): Unit {
        let ts = ResIn()
        let sr = StringReader(ts)
        try (r = sr) {
            @Expect(r.readToEnd(), "Hello World")
        }
        @Expect(sr.isClosed(), true)
        @Expect(ts.isClosed(), true)
    }

    @TestCase
    func stringWriterAutoClose(): Unit {
        let tos = ResOut()
        let sw = StringWriter(tos)
        try (r = sw) {
            r.write("wdata")
            r.flush()
        }
        @Expect(sw.isClosed(), true)
        @Expect(tos.isClosed(), true)
        @Expect(strOfB(readToEnd(tos.sink)), "wdata")
    }

    @TestCase
    func exceptionInsideStillClosesAndPropagates(): Unit {
        let ts = ResIn()
        let bis = BufferedInputStream(ts)
        var caught = ""
        try {
            try (r = bis) {
                r.read(Array<Byte>(4, repeat: 0))
                throw IOException("inside")
            }
        } catch (e: IOException) {
            caught = e.message
        }
        @Expect(caught, "inside")
        @Expect(bis.isClosed(), true)
        @Expect(ts.isClosed(), true)
    }
}

@Test
class TestPlainByteBufferWrapper {
    @TestCase
    func bufferedReaderOverPlainByteBufferBasics(): Unit {
        let bb = ByteBuffer("abc".toArray())
        let bis = BufferedInputStream(bb)
        @Expect(bis.readByte() == Some(97u8), true)
        @Expect(bis.length, 3)
    }
}
