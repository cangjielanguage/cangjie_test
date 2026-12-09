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
    func writeBitsLSB(value: Int64, n: Int64): Unit {
        var i: Int64 = 0
        while (i < n) {
            writeBit(((value >> i) & 1) == 1)
            i += 1
        }
    }
    func writeCodeMSB(code: Int64, n: Int64): Unit {
        var i: Int64 = n - 1
        while (i >= 0) {
            writeBit(((code >> i) & 1) == 1)
            i -= 1
        }
    }
    func alignByte(): Unit {
        while (bitPos % 8 != 0) { writeBit(false) }
    }
    func writeByteAligned(b: UInt8): Unit {
        let byteIdx = bitPos / 8
        ensure(byteIdx + 1)
        buf[byteIdx] = b
        bitPos += 8
    }
    func writeBytesAligned(arr: Array<UInt8>): Unit {
        var i: Int64 = 0
        while (i < arr.size) { writeByteAligned(arr[i]); i += 1 }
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

func storedBlock(w: BitWriter, data: Array<UInt8>, final!: Bool = false): Unit {
    w.writeBit(final)
    w.writeBit(false)
    w.writeBit(false)
    w.alignByte()
    let len = data.size
    w.writeByteAligned(UInt8(len % 256))
    w.writeByteAligned(UInt8(len / 256 % 256))
    w.writeByteAligned(UInt8((65535 - len) % 256))
    w.writeByteAligned(UInt8((65535 - len) / 256 % 256))
    w.writeBytesAligned(data)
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

func fixedStart(w: BitWriter, final!: Bool = false): Unit {
    w.writeBit(final)
    w.writeBit(true)
    w.writeBit(false)
}

func lenExtraBits(code: Int64): Int64 {
    let t: Array<Int64> = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0]
    return t[code - 257]
}

func fixedMatch(w: BitWriter, lenCode: Int64, lenExtraVal: Int64, distCode: Int64, distExtraVal: Int64, distBits!: Int64 = 0): Unit {
    if (lenCode <= 279) {
        w.writeCodeMSB(lenCode - 256, 7)
    } else {
        w.writeCodeMSB(0xC0 + lenCode - 280, 8)
    }
    if (lenCode <= 285) {
        let eb = lenExtraBits(lenCode)
        if (eb > 0) { w.writeBitsLSB(lenExtraVal, eb) }
    }
    w.writeCodeMSB(distCode, 5)
    if (distBits > 0) { w.writeBitsLSB(distExtraVal, distBits) }
}

@Test
class TestDeflateCraftedMatches {
    @TestCase
    func maxLen258Dist1(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedLit(w, 97)
        fixedMatch(w, 285, 0, 0, 0)
        fixedEOB(w)
        let expected = Array<UInt8>(259, repeat: 97)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got, expected)
    }

    @TestCase
    func basicMatchDist2Len4(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedLit(w, 88)
        fixedLit(w, 89)
        fixedMatch(w, 258, 0, 1, 0)
        fixedEOB(w)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got, "XYXYXY".toArray())
    }

    @TestCase
    func dist32768WindowBoundary(): Unit {
        let hist = Array<UInt8>(32768, {i => UInt8((i * 7 + 3) % 256)})
        let w = BitWriter()
        storedBlock(w, hist)
        fixedStart(w, final: true)
        fixedMatch(w, 257, 0, 29, 8191, distBits: 13)
        fixedEOB(w)
        let expected = appendBytes(hist, [hist[0], hist[1], hist[2]])
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got, expected)
    }

    @TestCase
    func dist32768WithShortHistoryRejected(): Unit {
        let hist = Array<UInt8>(32767, {i => UInt8((i * 5 + 1) % 256)})
        let w = BitWriter()
        storedBlock(w, hist)
        fixedStart(w, final: true)
        fixedMatch(w, 257, 0, 29, 8191, distBits: 13)
        fixedEOB(w)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func dist32769TooFarRejected(): Unit {
        let hist = Array<UInt8>(10, {i => UInt8(65 + i)})
        let w = BitWriter()
        storedBlock(w, hist)
        fixedStart(w, final: true)
        fixedMatch(w, 257, 0, 29, 8192, distBits: 13)
        fixedEOB(w)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func invalidDistCode30Rejected(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedLit(w, 65)
        fixedMatch(w, 257, 0, 30, 0)
        fixedEOB(w)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func invalidLenCode286Rejected(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedLit(w, 65)
        fixedMatch(w, 286, 0, 0, 0)
        fixedEOB(w)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func matchWithoutHistoryRejected(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedMatch(w, 257, 0, 0, 0)
        fixedEOB(w)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }
}
