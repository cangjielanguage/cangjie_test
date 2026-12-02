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

func cat(parts: Array<Array<UInt8>>): Array<UInt8> {
    var total: Int64 = 0
    for (p in parts) { total += p.size }
    let out = Array<UInt8>(total, repeat: 0)
    var off: Int64 = 0
    for (p in parts) {
        var i: Int64 = 0
        while (i < p.size) { out[off + i] = p[i]; i += 1 }
        off += p.size
    }
    return out
}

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

func decompressKind(arr: Array<UInt8>): (String, Int64) {
    var r = "OK"
    var total: Int64 = 0
    try {
        let out = ByteBuffer()
        let d = DecompressInputStream(ByteBuffer(arr), wrap: GzipFormat)
        let b = Array<UInt8>(1024, repeat: 0)
        while (true) {
            let n = d.read(b)
            if (n == 0) { break }
            total += n
        }
        d.close()
    } catch (e: ZlibException) {
        r = "ZLIBEX"
    } catch (e: Exception) {
        r = "OTHER"
    }
    return (r, total)
}

func fillStr(dst: Array<UInt8>, off: Int64, s: String): Unit {
    let b = s.toArray()
    var i = 0
    while (i < b.size) { dst[off + i] = b[i]; i += 1 }
}

func spliceExtra(gz: Array<UInt8>, extra: Array<UInt8>): Array<UInt8> {
    let head = Array<UInt8>(10, repeat: 0)
    var i: Int64 = 0
    while (i < 10) { head[i] = gz[i]; i += 1 }
    head[3] = head[3] | 0x04
    let xl = Array<UInt8>(2, repeat: 0)
    xl[0] = UInt8(extra.size % 256)
    xl[1] = UInt8(extra.size / 256)
    return cat([head, xl, extra, gz[10..gz.size]])
}

@Test
class TestZlibStructuredFuzz {
    @TestCase
    func truncationSweepEnclosed(): Unit {
        let m = compressGzip("truncate sweep payload 0123456789".toArray())
        var other = 0
        var i: Int64 = 0
        while (i < m.size) {
            let (k, _) = decompressKind(m[0..i])
            if (k == "OTHER") { other += 1 }
            i += 1
        }
        @Assert(other, 0)
    }

    @TestCase
    func headerBitFlipEnclosed(): Unit {
        let m = compressGzip("bit flip sweep payload abcdefgh".toArray())
        var other = 0
        var byte: Int64 = 0
        let head = if (m.size < 30) { m.size } else { 30 }
        while (byte < head) {
            var bit = 0
            while (bit < 8) {
                var mutArr = Array<UInt8>(m.size, repeat: 0)
                var k: Int64 = 0
                while (k < m.size) { mutArr[k] = m[k]; k += 1 }
                mutArr[byte] = mutArr[byte] ^ (UInt8(1) << UInt64(bit % 8))
                let (k2, _) = decompressKind(mutArr)
                if (k2 == "OTHER") { other += 1 }
                bit += 1
            }
            byte += 1
        }
        @Assert(other, 0)
    }

    @TestCase
    func reservedFlagBitsRejected(): Unit {
        let body = compressGzip("reserved flags payload".toArray())
        var rejected = 0
        var mask: UInt8 = 0x20;
        while (mask != 0) {
            var m = Array<UInt8>(body.size, repeat: 0)
            var k: Int64 = 0
            while (k < body.size) { m[k] = body[k]; k += 1 }
            m[3] = m[3] | mask
            let (k2, _) = decompressKind(m)
            if (k2 == "ZLIBEX") { rejected += 1 }
            mask = mask << 1
        }
        @Assert(rejected, 3)
    }

    @TestCase
    func xlenLieEnclosed(): Unit {
        let payload = "xlen lie payload".toArray()
        let legal = spliceExtra(compressGzip(payload), [0x42, 0x43, 0x02, 0x00, 0x78, 0x79])
        let (k0, t0) = decompressKind(legal)
        @Assert(k0, "OK")
        @Assert(t0, payload.size)
        var lie = Array<UInt8>(legal.size, repeat: 0)
        var k: Int64 = 0
        while (k < legal.size) { lie[k] = legal[k]; k += 1 }
        lie[10] = 0xE8
        lie[11] = 0x03
        let (k1, _) = decompressKind(lie)
        @Assert(k1 != "OTHER", true)
        var lie2 = Array<UInt8>(legal.size, repeat: 0)
        k = 0
        while (k < legal.size) { lie2[k] = legal[k]; k += 1 }
        lie2[10] = 0
        lie2[11] = 0
        let (k2, _) = decompressKind(lie2)
        @Assert(k2 != "OTHER", true)
    }

    @TestCase
    func memberChain50DecompressesAll(): Unit {
        let parts = ArrayList<Array<UInt8>>()
        var expect: Int64 = 0
        var i: Int64 = 0
        while (i < 50) {
            let payload = "m${i}x".toArray()
            parts.add(compressGzip(payload))
            expect += payload.size
            i += 1
        }
        let all = cat(parts.toArray())
        let (k, total) = decompressKind(all)
        @Assert(k, "OK")
        @Assert(total, expect)
    }

    @TestCase
    func garbageAfterMemberEnclosed(): Unit {
        let g1 = compressGzip("garbage tail member".toArray())
        let garbage: Array<UInt8> = [0xDE, 0xAD, 0xBE, 0xEF, 0x00, 0x01]
        let mixed = cat([g1, garbage, g1])
        let (k, _) = decompressKind(mixed)
        @Assert(k != "OTHER", true)
    }
}
