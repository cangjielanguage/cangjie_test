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
import stdx.compress.tar.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

class BitWriter {
    var buf: Array<UInt8>
    var bitPos: Int64
    init() { buf = Array<UInt8>(64, repeat: 0); bitPos = 0 }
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
        if (b) { buf[byteIdx] = buf[byteIdx] | (UInt8(1) << UInt64(bitPos % 8)) }
        bitPos += 1
    }
    func writeCodeMSB(code: Int64, n: Int64): Unit {
        var i: Int64 = n - 1
        while (i >= 0) { writeBit(((code >> i) & 1) == 1); i -= 1 }
    }
    func alignByte(): Unit { while (bitPos % 8 != 0) { writeBit(false) } }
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

func copyArr(a: Array<UInt8>): Array<UInt8> {
    let o = Array<UInt8>(a.size, repeat: 0)
    var i: Int64 = 0
    while (i < a.size) { o[i] = a[i]; i += 1 }
    return o
}

func sliceArr(a: Array<UInt8>, n: Int64): Array<UInt8> {
    if (n >= a.size) { return a }
    return copyArr(a[0..n])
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

func zlibMsg(arr: Array<UInt8>, wrap: WrapType): String {
    try {
        let d = DecompressInputStream(bufOf(arr), wrap: wrap)
        let b = Array<UInt8>(1024, repeat: 0)
        while (true) {
            let n = d.read(b)
            if (n == 0) { break }
        }
        d.close()
        return "OK"
    } catch (e: ZlibException) {
        return e.message
    } catch (e: Exception) {
        return "OTHER:${e.message}"
    }
}

func tarMsg(bytes: Array<UInt8>): String {
    try {
        let r = TarReader(bufOf(bytes))
        for (e in r.iterator()) {
            if (let Some(s) <- e.stream) {
                let one = Array<UInt8>(8192, repeat: 0)
                while (true) {
                    let n = s.read(one)
                    if (n == 0) { break }
                }
            }
        }
        return "OK"
    } catch (e: TarException) {
        return e.message
    } catch (e: Exception) {
        return "OTHER:${e.message}"
    }
}

func buildUstarArchive(): Array<UInt8> {
    File.writeTo(Path("tax_src.txt"), "taxonomy-tar".toArray())
    let buf = ByteBuffer()
    let w = TarWriter(buf, TarEntryFormat.Ustar)
    w.write(Path("tax_src.txt"), entryName: "a.txt")
    w.finish()
    removeIfExists(Path("tax_src.txt"))
    return readToEnd(buf)
}

@Test
class TestZlibExceptionTaxonomy {
    @TestCase
    func semanticErrorsReportDataInvalid(): Unit {
        let badMagic: Array<UInt8> = [0x1F, 0x8C, 8, 0, 0, 0, 0, 0, 0, 3]
        @Assert(zlibMsg(badMagic, GzipFormat).contains("ZLIB_DATA_INVALID"), true)
        let gz = gzipOf("taxonomy-probe".toArray())
        let crcBad = copyArr(gz)
        crcBad[crcBad.size - 8] = crcBad[crcBad.size - 8] ^ 0xFF
        @Assert(zlibMsg(crcBad, GzipFormat).contains("ZLIB_DATA_INVALID"), true)
        let iszBad = copyArr(gz)
        iszBad[iszBad.size - 1] = iszBad[iszBad.size - 1] ^ 0xFF
        @Assert(zlibMsg(iszBad, GzipFormat).contains("ZLIB_DATA_INVALID"), true)
        let garbage = Array<UInt8>(256, {i => UInt8((i * 37 + 11) % 251)})
        @Assert(zlibMsg(garbage, GzipFormat).contains("ZLIB_DATA_INVALID"), true)
    }

    @TestCase
    func structuralDeflateErrorsReportDataInvalid(): Unit {
        let w = BitWriter()
        w.writeBit(true)
        w.writeBit(true)
        w.writeBit(true)
        w.alignByte()
        w.writeByteAligned(0)
        @Assert(zlibMsg(w.toBytes(), DeflateFormat).contains("ZLIB_DATA_INVALID"), true)
        let w2 = BitWriter()
        w2.writeBit(true)
        w2.writeBit(true)
        w2.writeBit(false)
        w2.writeCodeMSB(65 - 0x30, 8)
        w2.writeCodeMSB(1, 7)
        w2.writeCodeMSB(30, 5)
        w2.writeCodeMSB(0, 7)
        @Assert(zlibMsg(w2.toBytes(), DeflateFormat).contains("ZLIB_DATA_INVALID"), true)
    }

    @TestCase
    func truncationsReportUnexpectedEnd(): Unit {
        let gz = gzipOf("taxonomy-probe".toArray())
        @Assert(zlibMsg(sliceArr(gz, 5), GzipFormat).contains("Unexpected end of compressed data"), true)
        @Assert(zlibMsg(sliceArr(gz, gz.size - 12), GzipFormat).contains("Unexpected end of compressed data"), true)
        let st: Array<UInt8> = [0x01, 10, 0, 245, 255, 0x61, 0x62, 0x63]
        @Assert(zlibMsg(st, DeflateFormat).contains("Unexpected end of compressed data"), true)
    }

    @TestCase
    func tarChecksumMessageCarriesBothValues(): Unit {
        let full = buildUstarArchive()
        let badCk = copyArr(full)
        badCk[148] = badCk[148] ^ 0x01
        let msg = tarMsg(badCk)
        @Assert(msg.contains("Invalid checksum"), true)
        @Assert(msg.contains("got"), true)
        @Assert(msg.contains("expected"), true)
    }

    @TestCase
    func tarTruncationMessagesDistinguishHeaderAndData(): Unit {
        let full = buildUstarArchive()
        @Assert(tarMsg(sliceArr(full, 512)).contains("tar data block was read completely"), true)
        @Assert(tarMsg(sliceArr(full, 100)).contains("tar header was exactly read"), true)
        @Assert(tarMsg(Array<UInt8>(0, repeat: 0)).contains("tar header was exactly read"), true)
    }

    @TestCase
    func tarEndMarkerZoneClean(): Unit {
        let full = buildUstarArchive()
        @Assert(tarMsg(sliceArr(full, full.size - 512)), "OK")
    }
}
