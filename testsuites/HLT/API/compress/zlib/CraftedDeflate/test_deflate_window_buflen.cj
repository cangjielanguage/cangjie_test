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

func fixedStart(w: BitWriter, final!: Bool = false): Unit {
    w.writeBit(final)
    w.writeBit(true)
    w.writeBit(false)
}

func fixedEOB(w: BitWriter): Unit {
    w.writeCodeMSB(0, 7)
}

func compressGzipBufLen(data: Array<UInt8>, bufLen: Int64): Array<UInt8> {
    let src = ByteBuffer()
    src.write(data)
    let cbuf = ByteBuffer()
    let cis = CompressInputStream(src, wrap: GzipFormat, bufLen: bufLen)
    let one = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = cis.read(one)
        if (n == 0) { break }
        cbuf.write(one[0..n])
    }
    cis.close()
    return readToEnd(cbuf)
}

func decompressGzipBufLen(gz: Array<UInt8>, bufLen: Int64): Array<UInt8> {
    let out = ByteBuffer()
    let dis = DecompressInputStream(ByteBuffer(gz), wrap: GzipFormat, bufLen: bufLen)
    let one = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = dis.read(one)
        if (n == 0) { break }
        out.write(one[0..n])
    }
    dis.close()
    return readToEnd(out)
}

@Test
class TestDeflateWindowBufLen {
    @TestCase
    func dist3000MatchDecodesWithTinyBufLen(): Unit {
        let hist = Array<UInt8>(4096, {i => UInt8((i * 7 + 3) % 256)})
        let w = BitWriter()
        storedBlock(w, hist)
        fixedStart(w, final: true)
        w.writeCodeMSB(264 - 256, 7)
        w.writeCodeMSB(22, 5)
        w.writeBitsLSB(951, 10)
        fixedEOB(w)
        let expected = appendBytes(hist, hist[1096..1106])
        let bufLens = [1, 7, 31, 4096]
        var i: Int64 = 0
        while (i < bufLens.size) {
            let (k, got) = decodeKind(w.toBytes(), DeflateFormat, bufLen: bufLens[i])
            @Assert(k, "OK")
            @Assert(got, expected)
            i += 1
        }
    }

    @TestCase
    func compressBufLen1DecompressBufLenLarge(): Unit {
        let p1 = Array<UInt8>(32768, {i => UInt8((i * 31 + 7) % 256)})
        let tail = Array<UInt8>(512, {i => p1[i]})
        let payload = appendBytes(p1, tail)
        let gz = compressGzipBufLen(payload, 1)
        let out = decompressGzipBufLen(gz, 1048576)
        @Assert(out, payload)
    }

    @TestCase
    func compressBufLenLargeDecompressBufLen1(): Unit {
        let p1 = Array<UInt8>(32768, {i => UInt8((i * 13 + 5) % 256)})
        let tail = Array<UInt8>(512, {i => p1[i]})
        let payload = appendBytes(p1, tail)
        let gz = compressGzipBufLen(payload, 1048576)
        let out = decompressGzipBufLen(gz, 1)
        @Assert(out, payload)
    }
}
