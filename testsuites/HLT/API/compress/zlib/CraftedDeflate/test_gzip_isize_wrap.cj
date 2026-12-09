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

class BitWriter {
    var buf: Array<UInt8>
    var bitPos: Int64
    init() {
        buf = Array<UInt8>(64, repeat: 0)
        bitPos = 0
    }
    func ensure(cap: Int64): Unit {
        if (buf.size < cap) {
            var nc = buf.size
            while (nc < cap) { nc = nc * 2 }
            let nb = Array<UInt8>(nc, repeat: 0)
            var i: Int64 = 0
            while (i < buf.size) { nb[i] = buf[i]; i += 1 }
            buf = nb
        }
    }
    func writeBit(b: Bool): Unit {
        let byteIdx = bitPos / 8
        ensure(byteIdx + 1)
        if (b) {
            buf[byteIdx] = buf[byteIdx] | (UInt8(1) << UInt64(bitPos % 8))
        }
        bitPos += 1
    }
    func writeCodeMSB(code: Int64, n: Int64): Unit {
        var i: Int64 = n - 1
        while (i >= 0) {
            writeBit(((code >> i) & 1) == 1)
            i -= 1
        }
    }
    func toBytes(): Array<UInt8> {
        let n = (bitPos + 7) / 8
        let out = Array<UInt8>(n, repeat: 0)
        var i: Int64 = 0
        while (i < n) { out[i] = buf[i]; i += 1 }
        return out
    }
}

func appendBytes(dst: Array<UInt8>, src: Array<UInt8>): Array<UInt8> {
    let out = Array<UInt8>(dst.size + src.size, repeat: 0)
    var i: Int64 = 0
    while (i < dst.size) { out[i] = dst[i]; i += 1 }
    i = 0
    while (i < src.size) { out[dst.size + i] = src[i]; i += 1 }
    return out
}

func decodeKind(arr: Array<UInt8>, wrap: WrapType, bufLen!: Int64 = 4096): (String, Array<UInt8>) {
    var out = Array<UInt8>(0, repeat: 0)
    var kind = "OK"
    try {
        let d = DecompressInputStream(ByteBuffer(arr), wrap: wrap, bufLen: bufLen)
        let b = Array<UInt8>(1024, repeat: 0)
        while (true) {
            let n = d.read(b)
            if (n == 0) { break }
            out = appendBytes(out, b[0..n])
        }
        d.close()
    } catch (e: ZlibException) {
        kind = "ZLIBEX"
    } catch (e: Exception) {
        kind = "OTHER"
    }
    return (kind, out)
}

func fixedStart(w: BitWriter, final!: Bool = false): Unit {
    w.writeBit(final)
    w.writeBit(true)
    w.writeBit(false)
}

func fixedLit(w: BitWriter, b: Int64): Unit {
    if (b < 144) {
        w.writeCodeMSB(0x30 + b, 8)
    } else {
        w.writeCodeMSB(0x190 + b - 144, 9)
    }
}

func fixedEOB(w: BitWriter): Unit {
    w.writeCodeMSB(0, 7)
}

func fixedBodyOf(text: Array<UInt8>): Array<UInt8> {
    let w = BitWriter()
    fixedStart(w, final: true)
    var i: Int64 = 0
    while (i < text.size) { fixedLit(w, Int64(text[i])); i += 1 }
    fixedEOB(w)
    return w.toBytes()
}

let CRC_POLY: UInt32 = 0xEDB88320
let CRC_ONES: UInt32 = 0xFFFFFFFF

func crc32(data: Array<UInt8>): Int64 {
    var crc: UInt32 = CRC_ONES
    var i: Int64 = 0
    while (i < data.size) {
        crc = crc ^ UInt32(Int64(data[i]))
        var b: Int64 = 0
        while (b < 8) {
            if ((crc & UInt32(1)) == UInt32(1)) {
                crc = (crc >> UInt64(1)) ^ CRC_POLY
            } else {
                crc = crc >> UInt64(1)
            }
            b += 1
        }
        i += 1
    }
    return Int64(crc ^ CRC_ONES)
}

func gzipWrap(body: Array<UInt8>, crc: Int64, isize: Int64, flg!: UInt8 = 0, mtime!: Int64 = 0): Array<UInt8> {
    let total = 10 + body.size + 8
    let out = Array<UInt8>(total, repeat: 0)
    out[0] = 0x1F
    out[1] = 0x8B
    out[2] = 8
    out[3] = flg
    out[4] = UInt8(mtime % 256)
    out[5] = UInt8(mtime / 256 % 256)
    out[6] = UInt8(mtime / 65536 % 256)
    out[7] = UInt8(mtime / 16777216 % 256)
    out[8] = 0
    out[9] = 3
    var i: Int64 = 0
    while (i < body.size) { out[10 + i] = body[i]; i += 1 }
    var off = 10 + body.size
    out[off] = UInt8(crc % 256)
    out[off + 1] = UInt8(crc / 256 % 256)
    out[off + 2] = UInt8(crc / 65536 % 256)
    out[off + 3] = UInt8(crc / 16777216 % 256)
    off += 4
    out[off] = UInt8(isize % 256)
    out[off + 1] = UInt8(isize / 256 % 256)
    out[off + 2] = UInt8(isize / 65536 % 256)
    out[off + 3] = UInt8(isize / 16777216 % 256)
    return out
}

@Test
class TestGzipIsizeWrap {
    @TestCase
    func crc32KnownAnswerVector(): Unit {
        @Assert(crc32("123456789".toArray()), 3421780262)
        @Assert(crc32(Array<UInt8>(0, repeat: 0)), 0)
    }

    @TestCase
    func gzipCrcKnownAnswerDecodes(): Unit {
        let payload = "123456789".toArray()
        let body = fixedBodyOf(payload)
        let gz = gzipWrap(body, crc32(payload), Int64(payload.size))
        let (k, got) = decodeKind(gz, GzipFormat)
        @Assert(k, "OK")
        @Assert(got, payload)
    }

    @TestCase
    func crcBitFlipRejected(): Unit {
        let payload = "123456789".toArray()
        let body = fixedBodyOf(payload)
        let bad = gzipWrap(body, crc32(payload), Int64(payload.size))
        bad[10 + body.size] = bad[10 + body.size] ^ 0x08
        let (k, _) = decodeKind(bad, GzipFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func isizeMinusOneRejected(): Unit {
        let payload = "123456789".toArray()
        let body = fixedBodyOf(payload)
        let gz = gzipWrap(body, crc32(payload), Int64(payload.size) - 1)
        let (k, _) = decodeKind(gz, GzipFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func isizePlusOneRejected(): Unit {
        let payload = "123456789".toArray()
        let body = fixedBodyOf(payload)
        let gz = gzipWrap(body, crc32(payload), Int64(payload.size) + 1)
        let (k, _) = decodeKind(gz, GzipFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func isizeAllOnesRejected(): Unit {
        let payload = "123456789".toArray()
        let body = fixedBodyOf(payload)
        let gz = gzipWrap(body, crc32(payload), 4294967295)
        let (k, _) = decodeKind(gz, GzipFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func isizeModulo2Pow32CanonicalAccepted(): Unit {
        let payload = "123456789".toArray()
        let body = fixedBodyOf(payload)
        let wrapped = (Int64(payload.size) + 4294967296) % 4294967296
        @Assert(wrapped, Int64(payload.size))
        let gz = gzipWrap(body, crc32(payload), wrapped)
        let (k, got) = decodeKind(gz, GzipFormat)
        @Assert(k, "OK")
        @Assert(got, payload)
    }

    @TestCase
    func mtimeUnknownAccepted(): Unit {
        let payload = "123456789".toArray()
        let body = fixedBodyOf(payload)
        let gz = gzipWrap(body, crc32(payload), Int64(payload.size), mtime: 4294967295)
        let (k, got) = decodeKind(gz, GzipFormat)
        @Assert(k, "OK")
        @Assert(got, payload)
    }

    @TestCase
    func emptyMemberAccepted(): Unit {
        let body = fixedBodyOf(Array<UInt8>(0, repeat: 0))
        let gz = gzipWrap(body, 0, 0)
        let (k, got) = decodeKind(gz, GzipFormat)
        @Assert(k, "OK")
        @Assert(got.size, 0)
    }
}
