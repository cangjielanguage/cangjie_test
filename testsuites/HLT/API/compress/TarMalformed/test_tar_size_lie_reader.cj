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

func octalField(value: Int64, width: Int64): Array<UInt8> {
    var v = value
    let digits = Array<UInt8>(width, repeat: 0x30)
    var i: Int64 = width - 1
    while (i >= 0 && v > 0) {
        digits[i] = 0x30 + UInt8(v % 8)
        v = v / 8
        i -= 1
    }
    return digits
}

let USTAR_MAGIC: Array<UInt8> = [0x75, 0x73, 0x74, 0x61, 0x72, 0x00, 0x30, 0x30]

func makeHeader(name: String, sizeField: Array<UInt8>, typeFlag: UInt8, magic: Array<UInt8>): Array<UInt8> {
    let h = Array<UInt8>(512, repeat: 0)
    let nb = name.toArray()
    var i: Int64 = 0
    while (i < nb.size && i < 100) { h[i] = nb[i]; i += 1 }
    i = 0
    while (i < 7) { h[100 + i] = 0x30; i += 1 }       // mode 0000000
    h[107] = 0x00
    i = 0
    while (i < 7) { h[108 + i] = 0x30; h[116 + i] = 0x30; i += 1 } // uid/gid
    h[115] = 0x00; h[123] = 0x00
    i = 0
    while (i < 12 && i < sizeField.size) { h[124 + i] = sizeField[i]; i += 1 } // size
    i = 0
    while (i < 11) { h[136 + i] = 0x30; i += 1 }      // mtime 0
    h[147] = 0x00
    h[156] = typeFlag
    i = 0
    while (i < magic.size && i < 8) { h[257 + i] = magic[i]; i += 1 }
    return h
}

func withChecksum(h: Array<UInt8>): Array<UInt8> {
    let g = Array<UInt8>(512, repeat: 0)
    var i: Int64 = 0
    while (i < 512) { g[i] = h[i]; i += 1 }
    i = 148
    while (i < 156) { g[i] = 0x20; i += 1 }
    var sum: Int64 = 0
    i = 0
    while (i < 512) { sum += Int64(g[i]); i += 1 }
    let chk = Array<UInt8>(8, repeat: 0x00)
    chk[6] = 0x20
    var v = sum
    var d: Int64 = 5
    while (d >= 0) {
        chk[d] = 0x30 + UInt8(v % 8)
        v = v / 8
        d -= 1
    }
    i = 0
    while (i < 8) { g[148 + i] = chk[i]; i += 1 }
    return g
}

func paxRecord(key: String, value: String): Array<UInt8> {
    let content = key + "=" + value
    var lineLen = content.toArray().size + 2 // + space + \n
    var digits = lineLen.toString().toArray().size
    while (lineLen.toString().toArray().size + 1 + content.toArray().size + 1 != lineLen) {
        lineLen = lineLen.toString().toArray().size + 1 + content.toArray().size + 1
        digits = lineLen.toString().toArray().size
    }
    let line = lineLen.toString() + " " + content + "\n"
    return line.toArray()
}

func parseKindOf(archive: Array<UInt8>): String {
    var kind = "OK"
    try {
        for (e in TarReader(ByteBuffer(archive)).iterator()) {
            if (let Some(s) <- e.stream) {
                let b = Array<UInt8>(4096, repeat: 0)
                while (true) {
                    let n = s.read(b)
                    if (n == 0) { break }
                }
            }
        }
    } catch (e: TarException) {
        kind = "TAREX: " + e.message
    } catch (e: Exception) {
        kind = "OTHER: " + e.message
    }
    return kind
}

@Test
class TestTarSizeLieReader {
    @TestCase
    func ustarSizeMaxNoData(): Unit {
        let h = withChecksum(makeHeader("liar.txt", octalField(68719476735, 12), 0x30, USTAR_MAGIC))
        let archive = cat([h])
        let kind = parseKindOf(archive)
        @Assert(kind.startsWith("TAREX"))
    }

    @TestCase
    func paxSizeInt64Max(): Unit {
        let rec = paxRecord("size", "9223372036854775807")
        let recLen = rec.size
        let pHdr = withChecksum(makeHeader("PaxHeaders/x", octalField(recLen, 12), 0x78, USTAR_MAGIC))
        let bodyPad = Array<UInt8>((recLen + 511) / 512 * 512 - recLen, repeat: 0)
        let mainHdr = withChecksum(makeHeader("x", octalField(0, 12), 0x30, USTAR_MAGIC))
        let archive = cat([pHdr, rec, bodyPad, mainHdr])
        let kind = parseKindOf(archive)
        @Assert(kind.startsWith("TAREX"))
    }

    @TestCase
    func paxSizeOverflowDigits(): Unit {
        let rec = paxRecord("size", "99999999999999999999")
        let recLen = rec.size
        let pHdr = withChecksum(makeHeader("PaxHeaders/x", octalField(recLen, 12), 0x78, USTAR_MAGIC))
        let bodyPad = Array<UInt8>((recLen + 511) / 512 * 512 - recLen, repeat: 0)
        let mainHdr = withChecksum(makeHeader("x", octalField(0, 12), 0x30, USTAR_MAGIC))
        let archive = cat([pHdr, rec, bodyPad, mainHdr])
        let kind = parseKindOf(archive)
        @Assert(!kind.startsWith("OTHER"))
    }

    @TestCase
    func gnuBase256SizeHuge(): Unit {
        let h = makeHeader("liar2.txt", Array<UInt8>(12, repeat: 0x30), 0x30, USTAR_MAGIC)
        let sf = Array<UInt8>(12, repeat: 0)
        sf[0] = 0x80          // base-256 marker, positive
        sf[1] = 0x80          // huge value (high bit set in first value byte)
        var i: Int64 = 0
        while (i < 12) { h[124 + i] = sf[i]; i += 1 }
        let archive = cat([withChecksum(h)])
        let kind = parseKindOf(archive)
        @Assert(!kind.startsWith("OTHER"))
    }
}
