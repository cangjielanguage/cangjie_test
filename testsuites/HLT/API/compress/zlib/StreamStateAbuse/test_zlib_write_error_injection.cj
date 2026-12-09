/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.io.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

class FailAfter <: OutputStream {
    var written: Int64 = 0
    let limit: Int64
    init(limit: Int64) { this.limit = limit }
    public func write(buffer: Array<Byte>): Unit {
        written += buffer.size
        if (written > limit) { throw IOException("injected sink failure") }
    }
}

class CountingSink <: OutputStream {
    var bytes: Array<UInt8> = Array<UInt8>(0, repeat: 0)
    public func write(buffer: Array<Byte>): Unit {
        let nb = Array<UInt8>(bytes.size + buffer.size, repeat: 0)
        var i = 0
        while (i < bytes.size) { nb[i] = bytes[i]; i += 1 }
        i = 0
        while (i < buffer.size) { nb[bytes.size + i] = buffer[i]; i += 1 }
        bytes = nb
    }
}

func bufOf(bytes: Array<UInt8>): ByteBuffer {
    let b = ByteBuffer()
    b.write(bytes)
    return b
}

func gzipOf(data: Array<UInt8>): Array<UInt8> {
    let cbuf = ByteBuffer()
    let cis = CompressInputStream(bufOf(data), wrap: GzipFormat)
    let one = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = cis.read(one)
        if (n == 0) { break }
        cbuf.write(one[0..n])
    }
    cis.close()
    return readToEnd(cbuf)
}

func classify(f: () -> Unit): String {
    try {
        f()
        return "OK"
    } catch (e: IOException) {
        return "IOEX"
    } catch (e: ZlibException) {
        return "ZLIBEX"
    } catch (e: Exception) {
        return "OTHER"
    }
}

@Test
class TestZlibWriteErrorInjection {
    @TestCase
    func flushEmitsHeaderBytesGzip(): Unit {
        let sink = CountingSink()
        let cos = CompressOutputStream(sink, wrap: GzipFormat)
        cos.write([72, 72, 72, 72, 72, 72, 72, 72])
        cos.flush()
        let visible = sink.bytes.size
        cos.close()
        @Assert(visible > 0)
        @Assert(sink.bytes.size > visible)
    }

    @TestCase
    func flushEmitsVisibleOutputDeflate(): Unit {
        let cbuf = ByteBuffer()
        let cos = CompressOutputStream(cbuf, wrap: DeflateFormat)
        cos.write([72, 72, 72, 72, 72, 72, 72, 72])
        cos.flush()
        let visible = cbuf.length
        cos.close()
        @Assert(visible > 0)
    }

    @TestCase
    func compressSinkFailureSurfacesAtClose(): Unit {
        let cos = CompressOutputStream(FailAfter(10), wrap: GzipFormat)
        let k = classify({ =>
            cos.write("close-failure-payload".toArray())
            cos.flush()
            cos.close()
        })
        @Assert(k, "IOEX")
        @Assert(classify({ => cos.close() }), "OK")
    }

    @TestCase
    func compressSinkFailureLargePayloadSurfacesException(): Unit {
        let payload = Array<UInt8>(204800, {i => UInt8((i * 31 + 7) % 256)})
        let cos = CompressOutputStream(FailAfter(1024), wrap: GzipFormat)
        let k = classify({ =>
            cos.write(payload)
            cos.close()
        })
        @Assert(k != "OK", true)
        @Assert(k != "OTHER", true)
    }

    @TestCase
    func decompressSinkFailureSurfacesByClose(): Unit {
        let gz = gzipOf("dos-failure-probe".toArray())
        let dos = DecompressOutputStream(FailAfter(0), wrap: GzipFormat)
        let k = classify({ =>
            dos.write(gz)
            dos.close()
        })
        @Assert(k, "IOEX")
    }

    @TestCase
    func decompressSinkWriteBufferedCloseThrows(): Unit {
        let gz = gzipOf("dos-close-probe".toArray())
        let dos = DecompressOutputStream(FailAfter(0), wrap: GzipFormat)
        let writeKind = classify({ => dos.write(gz) })
        let closeKind = classify({ => dos.close() })
        @Assert(writeKind, "OK")
        @Assert(closeKind, "IOEX")
    }
}
