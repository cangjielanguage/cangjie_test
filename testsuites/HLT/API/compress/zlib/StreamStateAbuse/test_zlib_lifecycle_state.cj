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

func decodeAll(d: DecompressInputStream): Int64 {
    let b = Array<UInt8>(1024, repeat: 0)
    var total: Int64 = 0
    while (true) {
        let n = d.read(b)
        if (n == 0) { break }
        total += n
    }
    return total
}

@Test
class TestZlibLifecycleState {
    @TestCase
    func doubleCloseCompressInputStream(): Unit {
        let cis = CompressInputStream(bufOf("lifecycle".toArray()), wrap: GzipFormat)
        let one = Array<UInt8>(256, repeat: 0)
        var total: Int64 = 0
        while (true) {
            let n = cis.read(one)
            if (n == 0) { break }
            total += n
        }
        cis.close()
        cis.close()
        @Assert(total > 0)
    }

    @TestCase
    func doubleCloseCompressOutputStream(): Unit {
        let sink = ByteBuffer()
        let cos = CompressOutputStream(sink, wrap: GzipFormat)
        cos.write("lifecycle".toArray())
        cos.close()
        cos.close()
        @Assert(readToEnd(sink).size > 0)
    }

    @TestCase
    func doubleCloseDecompressInputStream(): Unit {
        let dis = DecompressInputStream(bufOf(gzipOf("lifecycle".toArray())), wrap: GzipFormat)
        let total = decodeAll(dis)
        dis.close()
        dis.close()
        @Assert(total, 9)
    }

    @TestCase
    func doubleCloseDecompressOutputStream(): Unit {
        let sink = ByteBuffer()
        let dos = DecompressOutputStream(sink, wrap: GzipFormat)
        dos.write(gzipOf("lifecycle".toArray()))
        dos.close()
        dos.close()
        @Assert(readToEnd(sink).size, 9)
    }

    @TestCase
    func closeAfterDecodeExceptionSafe(): Unit {
        let gz = gzipOf("payload-to-corrupt".toArray())
        gz[gz.size - 6] = gz[gz.size - 6] ^ 0xFF
        let dis = DecompressInputStream(bufOf(gz), wrap: GzipFormat)
        var threw = false
        try {
            let _ = decodeAll(dis)
        } catch (e: ZlibException) {
            threw = true
        }
        dis.close()
        dis.close()
        @Assert(threw)
    }

    @TestCase
    func writeEmptyArrayThenClose(): Unit {
        let sink = ByteBuffer()
        let cos = CompressOutputStream(sink, wrap: GzipFormat)
        cos.write(Array<UInt8>(0, repeat: 0))
        cos.close()
        let gz = readToEnd(sink)
        let dis = DecompressInputStream(bufOf(gz), wrap: GzipFormat)
        let total = decodeAll(dis)
        dis.close()
        @Assert(total, 0)
    }

    @TestCase
    func flushRepeatedlyThenRoundtrip(): Unit {
        let payload = "flush-repeated-payload".toArray()
        let sink = ByteBuffer()
        let cos = CompressOutputStream(sink, wrap: GzipFormat)
        cos.write(payload)
        cos.flush()
        cos.flush()
        cos.flush()
        cos.close()
        let gz = readToEnd(sink)
        let dis = DecompressInputStream(bufOf(gz), wrap: GzipFormat)
        let out = ByteBuffer()
        let one = Array<UInt8>(1024, repeat: 0)
        while (true) {
            let n = dis.read(one)
            if (n == 0) { break }
            out.write(one[0..n])
        }
        dis.close()
        @Assert(readToEnd(out), payload)
    }

    @TestCase
    func sharedSourceSequentialConsumption(): Unit {
        let payload = "shared-source-payload".toArray()
        let src = bufOf(gzipOf(payload))
        let d1 = DecompressInputStream(src, wrap: GzipFormat)
        let d2 = DecompressInputStream(src, wrap: GzipFormat)
        let t1 = decodeAll(d1)
        d1.close()
        var kind = "OK"
        var t2: Int64 = 0
        try {
            t2 = decodeAll(d2)
            d2.close()
        } catch (e: ZlibException) {
            kind = "ZLIBEX"
        } catch (e: Exception) {
            kind = "OTHER"
        }
        @Assert(t1, Int64(payload.size))
        @Assert(kind != "OTHER", true)
        @Assert(t2 > 0, false)
    }
}
