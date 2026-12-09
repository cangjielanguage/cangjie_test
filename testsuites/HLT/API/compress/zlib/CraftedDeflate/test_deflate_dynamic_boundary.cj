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

func canonical(lengths: Array<Int64>): (Array<Int64>, Array<Int64>) {
    let n = lengths.size
    let codes = Array<Int64>(n, repeat: 0)
    let bits = Array<Int64>(n, repeat: 0)
    var maxLen: Int64 = 0
    var i: Int64 = 0
    while (i < n) {
        if (lengths[i] > maxLen) { maxLen = lengths[i] }
        i += 1
    }
    if (maxLen == 0) {
        return (codes, bits)
    }
    let blCount = Array<Int64>(maxLen + 1, repeat: 0)
    i = 0
    while (i < n) {
        if (lengths[i] > 0) { blCount[lengths[i]] = blCount[lengths[i]] + 1 }
        i += 1
    }
    let nextCode = Array<Int64>(maxLen + 1, repeat: 0)
    var code: Int64 = 0
    var b: Int64 = 1
    while (b <= maxLen) {
        code = (code + blCount[b - 1]) << 1
        nextCode[b] = code
        b += 1
    }
    i = 0
    while (i < n) {
        let l = lengths[i]
        if (l > 0) {
            bits[i] = l
            codes[i] = nextCode[l]
            nextCode[l] = nextCode[l] + 1
        }
        i += 1
    }
    return (codes, bits)
}

func emitSym(w: BitWriter, codes: Array<Int64>, bits: Array<Int64>, sym: Int64): Unit {
    w.writeCodeMSB(codes[sym], bits[sym])
}

let CL_ORDER: Array<Int64> = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1]

func dynHeader(w: BitWriter, hlit: Int64, hdist: Int64, hclen: Int64, clLen: Array<Int64>): (Array<Int64>, Array<Int64>) {
    w.writeBit(true)
    w.writeBit(false)
    w.writeBit(true)
    w.writeBitsLSB(hlit, 5)
    w.writeBitsLSB(hdist, 5)
    w.writeBitsLSB(hclen, 4)
    let n = hclen + 4
    var i: Int64 = 0
    while (i < n) {
        w.writeBitsLSB(clLen[CL_ORDER[i]], 3)
        i += 1
    }
    return canonical(clLen)
}

@Test
class TestDeflateDynamicBoundary {
    @TestCase
    func validMinimalDynamicBlock(): Unit {
        let w = BitWriter()
        let clLen = Array<Int64>(19, repeat: 0)
        clLen[0] = 1
        clLen[1] = 1
        let (clCodes, clBits) = dynHeader(w, 0, 0, 14, clLen)
        emitSym(w, clCodes, clBits, 1)
        var z: Int64 = 0
        while (z < 255) { emitSym(w, clCodes, clBits, 0); z += 1 }
        emitSym(w, clCodes, clBits, 1)
        emitSym(w, clCodes, clBits, 0)
        let litLen = Array<Int64>(257, repeat: 0)
        litLen[0] = 1
        litLen[256] = 1
        let (litCodes, litBits) = canonical(litLen)
        emitSym(w, litCodes, litBits, 0)
        emitSym(w, litCodes, litBits, 256)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got.size, 1)
        @Assert(Int64(got[0]), 0)
    }

    @TestCase
    func hlit286Hdist30BoundaryValid(): Unit {
        let w = BitWriter()
        let clLen = Array<Int64>(19, repeat: 0)
        clLen[0] = 1
        clLen[1] = 1
        let (clCodes, clBits) = dynHeader(w, 29, 29, 14, clLen)
        emitSym(w, clCodes, clBits, 1)
        var z: Int64 = 0
        while (z < 255) { emitSym(w, clCodes, clBits, 0); z += 1 }
        emitSym(w, clCodes, clBits, 1)
        z = 0
        while (z < 29) { emitSym(w, clCodes, clBits, 0); z += 1 }
        z = 0
        while (z < 30) { emitSym(w, clCodes, clBits, 0); z += 1 }
        let litLen = Array<Int64>(257, repeat: 0)
        litLen[0] = 1
        litLen[256] = 1
        let (litCodes, litBits) = canonical(litLen)
        emitSym(w, litCodes, litBits, 0)
        emitSym(w, litCodes, litBits, 256)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got.size, 1)
        @Assert(Int64(got[0]), 0)
    }

    @TestCase
    func hlit287Rejected(): Unit {
        let w = BitWriter()
        let clLen = Array<Int64>(19, repeat: 0)
        let _ = dynHeader(w, 30, 0, 0, clLen)
        var i: Int64 = 0
        while (i < 4) { w.writeBitsLSB(0, 3); i += 1 }
        w.alignByte()
        w.writeByteAligned(0)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func hdist31Rejected(): Unit {
        let w = BitWriter()
        let clLen = Array<Int64>(19, repeat: 0)
        let _ = dynHeader(w, 0, 30, 0, clLen)
        var i: Int64 = 0
        while (i < 4) { w.writeBitsLSB(0, 3); i += 1 }
        w.alignByte()
        w.writeByteAligned(0)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }

    @TestCase
    func incompleteCodeLengthSetRejected(): Unit {
        let w = BitWriter()
        let clLen = Array<Int64>(19, repeat: 0)
        clLen[0] = 1
        let _ = dynHeader(w, 0, 0, 0, clLen)
        w.alignByte()
        w.writeByteAligned(0)
        w.writeByteAligned(0)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }
}
