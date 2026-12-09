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

func bufOf(bytes: Array<UInt8>): ByteBuffer {
    let b = ByteBuffer()
    b.write(bytes)
    return b
}

func gzipHeaderOf(level: CompressLevel): Array<UInt8> {
    let cbuf = ByteBuffer()
    let cis = CompressInputStream(bufOf([72, 72, 72, 72, 72, 72, 72, 72]), wrap: GzipFormat, compressLevel: level)
    let one = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = cis.read(one)
        if (n == 0) { break }
        cbuf.write(one[0..n])
    }
    cis.close()
    let gz = readToEnd(cbuf)
    return gz[0..10]
}

func buildTarWith(format: TarEntryFormat, name: String): Array<UInt8> {
    File.writeTo(Path("whc_src.txt"), "header-contract".toArray())
    let buf = ByteBuffer()
    let w = TarWriter(buf, format)
    w.write(Path("whc_src.txt"), entryName: name)
    w.finish()
    removeIfExists(Path("whc_src.txt"))
    return readToEnd(buf)
}

func regionAllZero(raw: Array<UInt8>, start: Int64, end: Int64): Bool {
    var i: Int64 = start
    while (i < end) {
        if (raw[i] != 0) { return false }
        i += 1
    }
    return true
}

func magicMatches(raw: Array<UInt8>, expected: Array<UInt8>): Bool {
    var i: Int64 = 0
    while (i < expected.size) {
        if (raw[257 + i] != expected[i]) { return false }
        i += 1
    }
    return true
}

let USTAR_MAGIC: Array<UInt8> = [117, 115, 116, 97, 114, 0, 48, 48]
let GNU_MAGIC: Array<UInt8> = [117, 115, 116, 97, 114, 32, 32, 0]

@Test
class TestWriterHeaderContract {
    @TestCase
    func ustarMagicIsPosixUstar(): Unit {
        let raw = buildTarWith(TarEntryFormat.Ustar, "a.txt")
        @Assert(magicMatches(raw, USTAR_MAGIC), true)
    }

    @TestCase
    func ustarShortNamePrefixAllZero(): Unit {
        let raw = buildTarWith(TarEntryFormat.Ustar, "a.txt")
        @Assert(regionAllZero(raw, 345, 500), true)
    }

    @TestCase
    func gnuMagicIsGnuFormat(): Unit {
        let raw = buildTarWith(TarEntryFormat.Gnu, "a.txt")
        @Assert(magicMatches(raw, GNU_MAGIC), true)
    }

    @TestCase
    func gnuShortNamePrefixAllZero(): Unit {
        let raw = buildTarWith(TarEntryFormat.Gnu, "a.txt")
        @Assert(regionAllZero(raw, 345, 500), true)
    }

    @TestCase
    func gzipHeaderMtimeAndFlgZero(): Unit {
        let h = gzipHeaderOf(DefaultCompression)
        @Assert(Int64(h[3]), 0)
        @Assert(Int64(h[4]), 0)
        @Assert(Int64(h[5]), 0)
        @Assert(Int64(h[6]), 0)
        @Assert(Int64(h[7]), 0)
    }

    @TestCase
    func gzipHeaderOsByteWindowsContract(): Unit {
        let levels = [BestSpeed, DefaultCompression, BestCompression]
        var i: Int64 = 0
        while (i < 3) {
            let h = gzipHeaderOf(levels[i])
            let os = Int64(h[9])
            @Assert(os == 0 || os == 3 || os == 255, true)
            i += 1
        }
    }

    @TestCase
    func gzipHeaderXflLevelMapping(): Unit {
        @Assert(Int64(gzipHeaderOf(BestSpeed)[8]), 4)
        @Assert(Int64(gzipHeaderOf(BestCompression)[8]), 2)
        let xfl6 = Int64(gzipHeaderOf(DefaultCompression)[8])
        @Assert(xfl6 == 0 || xfl6 == 2 || xfl6 == 4, true)
    }

    @TestCase
    func rawDeflateTrailingJunkTolerated(): Unit {
        let junk: Array<UInt8> = [0x03, 0x00, 0xDE, 0xAD, 0xBE, 0xEF]
        var kind = "OK"
        try {
            let d = DecompressInputStream(bufOf(junk), wrap: DeflateFormat)
            let b = Array<UInt8>(256, repeat: 0)
            while (true) {
                let n = d.read(b)
                if (n == 0) { break }
            }
            d.close()
        } catch (e: ZlibException) {
            kind = "ZLIBEX"
        } catch (e: Exception) {
            kind = "OTHER"
        }
        @Assert(kind, "OK")
    }
}
