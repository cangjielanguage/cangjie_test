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

@Test
class TestDeflateCraftedBlocks {
    @TestCase
    func singleStoredBlockLegal(): Unit {
        let w = BitWriter()
        let payload = "HelloStored1".toArray()
        storedBlock(w, payload, final: true)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got, payload)
    }

    @TestCase
    func twoStoredBlocksConcatenate(): Unit {
        let w = BitWriter()
        storedBlock(w, "AB".toArray())
        storedBlock(w, "CD".toArray(), final: true)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got, "ABCD".toArray())
    }

    @TestCase
    func emptyStoredBlockThenFixedLiterals(): Unit {
        let w = BitWriter()
        storedBlock(w, Array<UInt8>(0, repeat: 0))
        fixedStart(w, final: true)
        fixedLit(w, 0x41)
        fixedEOB(w)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got, "A".toArray())
    }

    @TestCase
    func fixedHuffmanAsciiLiterals(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedLit(w, 97)
        fixedLit(w, 98)
        fixedLit(w, 99)
        fixedEOB(w)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got, "abc".toArray())
    }

    @TestCase
    func fixedHuffmanHighLiteralNineBits(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedLit(w, 0xE8)
        fixedEOB(w)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got.size, 1)
        @Assert(Int64(got[0]), 0xE8)
    }

    @TestCase
    func fixedLiteralMixedLowHigh(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedLit(w, 0x41)
        fixedLit(w, 0xE8)
        fixedEOB(w)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got.size, 2)
        @Assert(Int64(got[0]), 0x41)
        @Assert(Int64(got[1]), 0xE8)
    }

    @TestCase
    func emptyFixedBlockOutputsEmpty(): Unit {
        let w = BitWriter()
        fixedStart(w, final: true)
        fixedEOB(w)
        let (k, got) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "OK")
        @Assert(got.size, 0)
    }

    @TestCase
    func reservedBlockTypeRejected(): Unit {
        let w = BitWriter()
        w.writeBit(true)
        w.writeBit(true)
        w.writeBit(true)
        w.alignByte()
        w.writeByteAligned(0)
        w.writeByteAligned(0)
        let (k, _) = decodeKind(w.toBytes(), DeflateFormat)
        @Assert(k, "ZLIBEX")
    }
}
