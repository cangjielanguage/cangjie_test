/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime License Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import std.collection.*
import std.io.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

func compressGzip(data: Array<UInt8>): Array<UInt8> {
    let src = ByteBuffer()
    src.write(data)
    let cbuf = ByteBuffer()
    let cis = CompressInputStream(src, wrap: GzipFormat)
    let buf = Array<UInt8>(1024, repeat: 0)
    while (true) {
        let n = cis.read(buf)
        if (n == 0) { break }
        cbuf.write(buf[0..n])
    }
    cis.close()
    return readToEnd(cbuf)
}

func decompressGzip(buf: ByteBuffer): Array<UInt8> {
    let out = ByteBuffer()
    let dis = DecompressInputStream(buf, wrap: GzipFormat)
    let one = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = dis.read(one)
        if (n == 0) { break }
        out.write(one[0..n])
    }
    dis.close()
    return readToEnd(out)
}

func decompressKind(arr: Array<UInt8>): String {
    var r = "OK"
    try {
        let _ = decompressGzip(ByteBuffer(arr))
    } catch (e: ZlibException) {
        r = "ZLIBEX"
    } catch (e: Exception) {
        r = "OTHER"
    }
    return r
}

@Test
class TestZlibIssueRegressions {
    @TestCase
    func emptyGzipCloseEmitsValidMember(): Unit {
        let gz = ByteBuffer()
        let cw = CompressOutputStream(gz, wrap: GzipFormat)
        cw.close()
        let n = gz.length
        @Assert(n >= 20)
        gz.seek(Begin(0))
        @Assert(decompressGzip(gz).size, 0)
    }

    @TestCase
    func emptyDeflateRoundtrip(): Unit {
        let gz = ByteBuffer()
        let cw = CompressOutputStream(gz, wrap: DeflateFormat)
        cw.close()
        @Assert(gz.length > 0)
        gz.seek(Begin(0))
        let out = ByteBuffer()
        let d = DecompressOutputStream(out, wrap: DeflateFormat)
        d.write(readToEnd(gz))
        d.close()
        @Assert(readToEnd(out).size, 0)
    }

    @TestCase
    func emptyMemberThenValidMember(): Unit {
        let emptyMember: Array<UInt8> = [
            0x1F, 0x8B, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x03,
            0x03, 0x00,
            0x00, 0x00, 0x00, 0x00,
            0x00, 0x00, 0x00, 0x00
        ]
        let g2 = compressGzip("real payload after empty member".toArray())
        let buf = ByteBuffer()
        buf.write(emptyMember)
        buf.write(g2)
        @Assert(decompressGzip(buf), "real payload after empty member".toArray())
    }

    @TestCase
    func truncatedSecondMemberMustError(): Unit {
        let g1 = compressGzip("first member payload".toArray())
        let g2 = compressGzip("second member payload".toArray())
        let m = ArrayList<UInt8>()
        for (b in g1) { m.add(b) }
        var i = 0
        while (i < 10) {
            m.add(g2[i])
            i += 1
        }
        @Assert(decompressKind(m.toArray()), "ZLIBEX")
    }

    @TestCase
    func multiMemberViaDecompressOutputStream(): Unit {
        let g1 = compressGzip("first member payload".toArray())
        let g2 = compressGzip("second member payload".toArray())
        let arr = ArrayList<UInt8>()
        for (b in g1) { arr.add(b) }
        for (b in g2) { arr.add(b) }
        let out = ByteBuffer()
        let d = DecompressOutputStream(out, wrap: GzipFormat)
        d.write(arr.toArray())
        d.close()
        @Assert(readToEnd(out).size, 41)
    }

    @TestCase
    func ratio16mZerosDecompressesFully(): Unit {
        let zeros = Array<UInt8>(16000000, repeat: 0)
        let gz = ByteBuffer()
        let cw = CompressOutputStream(gz, wrap: GzipFormat)
        cw.write(zeros)
        cw.close()
        gz.seek(Begin(0))
        var kind = "OK"
        var msg = ""
        var got: Int64 = -1
        try {
            got = decompressGzip(gz).size
        } catch (e: ZlibException) {
            kind = "ZLIBEX"
            msg = e.message
        } catch (e: Exception) {
            kind = "OTHER"
            msg = e.message
        }
        println("ratio16m: kind=${kind} got=${got} msg=${msg}")
        @Assert(kind, "OK")
        @Assert(got, 16000000)
    }

    @TestCase
    func decompressOutSecondCloseIsIdempotent(): Unit {
        let g1 = compressGzip("idempotent close".toArray())
        let out = ByteBuffer()
        let d = DecompressOutputStream(out, wrap: GzipFormat)
        d.write(g1)
        d.close()
        var secondCloseThrew = false
        try {
            d.close()
        } catch (e: ZlibException) {
            secondCloseThrew = true
        }
        @Assert(secondCloseThrew, false)
    }
}
