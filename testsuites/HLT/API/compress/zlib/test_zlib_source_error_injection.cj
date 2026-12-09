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

import std.fs.*
import std.io.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

class FailingSource <: InputStream {
    let data: Array<UInt8>
    var pos: Int64 = 0
    let failAt: Int64
    init(d: Array<UInt8>, failAfter: Int64) { data = d; failAt = failAfter }
    public func read(outBuf: Array<Byte>): Int64 {
        if (pos >= data.size) { return 0 }
        if (pos >= failAt) { throw IOException("source-died-mid-stream") }
        let want = if (outBuf.size < (data.size - pos)) { outBuf.size } else { (data.size - pos) }
        var n: Int64 = 0
        while (n < want && pos < data.size && pos < failAt) { outBuf[n] = data[pos]; pos += 1; n += 1 }
        return n
    }
    public func close(): Unit { }
}

class ShortSource <: InputStream {
    let data: Array<UInt8>
    var served: Int64 = 0
    init(d: Array<UInt8>) { data = d }
    public func read(outBuf: Array<Byte>): Int64 {
        if (served >= data.size / 2) { return 0 }
        let want = if (outBuf.size < (data.size / 2 - served)) { outBuf.size } else { (data.size / 2 - served) }
        var n: Int64 = 0
        while (n < want && served < data.size / 2) { outBuf[n] = data[served]; served += 1; n += 1 }
        return n
    }
    public func close(): Unit { }
}

func makeGz(payload: Array<UInt8>): Array<UInt8> {
    let gz = ByteBuffer()
    let cw = CompressOutputStream(gz, wrap: GzipFormat)
    cw.write(payload)
    cw.close()
    return readToEnd(gz)
}

func decodeKindOf(src: InputStream, wrap: WrapType): String {
    var kind = "OK"
    try {
        let out = ByteBuffer()
        let dis = DecompressInputStream(src, wrap: wrap)
        let b = Array<UInt8>(4096, repeat: 0)
        while (true) {
            let n = dis.read(b)
            if (n == 0) { break }
            out.write(b[0..n])
        }
        dis.close()
        let _ = readToEnd(out)
    } catch (e: ZlibException) { kind = "ZLIBEX" }
    catch (e: IOException) { kind = "IOX" }
    catch (e: Exception) { kind = "OTHER" }
    return kind
}

@Test
class TestZlibSourceErrorInjection {
    @TestCase
    func compressSourceIOExceptionPassesThrough(): Unit {
        var data = Array<UInt8>(4096, {i => UInt8(i % 251)})
        var kind = "OK"
        try {
            let out = ByteBuffer()
            let cis = CompressInputStream(FailingSource(data, 100), wrap: GzipFormat)
            let b = Array<UInt8>(4096, repeat: 0)
            while (true) { let n = cis.read(b); if (n == 0) { break }; out.write(b[0..n]) }
            cis.close()
        } catch (e: ZlibException) { kind = "ZLIBEX" }
        catch (e: IOException) { kind = "IOX" }
        catch (e: Exception) { kind = "OTHER" }
        @Assert(kind, "IOX")
    }

    @TestCase
    func decompressSourceIOExceptionPropagatesAsIO(): Unit {
        let payload: Array<UInt8> = "source-error-injection-payload-0123456789\n".toArray()
        let gz = makeGz(payload)
        @Assert(decodeKindOf(FailingSource(gz, 100), GzipFormat), "IOX")
    }

    @TestCase
    func decompressPrematureEofIsTruncation(): Unit {
        let payload: Array<UInt8> = "premature-eof-payload-0123456789\n".toArray()
        let gz = makeGz(payload)
        @Assert(decodeKindOf(ShortSource(gz), GzipFormat), "ZLIBEX")
    }
}
