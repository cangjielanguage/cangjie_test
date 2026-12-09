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

func buildMember(payload: Array<UInt8>): Array<UInt8> {
    let gz = ByteBuffer()
    let cw = CompressOutputStream(gz, wrap: GzipFormat)
    cw.write(payload)
    cw.close()
    let a = Array<UInt8>(65536, repeat: 0)
    let n = gz.read(a)
    return a[0..n].toArray()
}

func totalDecompressed(gzArr: Array<UInt8>): Int64 {
    let d = DecompressInputStream(ByteBuffer(gzArr), wrap: GzipFormat)
    let b = Array<UInt8>(4096, repeat: 0)
    var total: Int64 = 0
    var err = ""
    while (true) {
        let r = d.read(b)
        if (r == 0) { break }
        total += r
    }
    d.close()
    return total
}

@Test
class TestZlibGarbageTailBoundary {
    @TestCase
    func tail4BytesIgnored(): Unit {
        let payload: Array<UInt8> = "tailbound1".toArray()
        let m = buildMember(payload)
        let withTail = Array<UInt8>(m.size + 4, repeat: 0)
        var i: Int64 = 0
        while (i < m.size) { withTail[i] = m[i]; i += 1 }
        withTail[m.size] = 0xDE; withTail[m.size + 1] = 0xAD
        withTail[m.size + 2] = 0xBE; withTail[m.size + 3] = 0xEF
        @Assert(totalDecompressed(withTail), payload.size)
    }

    @TestCase
    func tail9BytesIgnored(): Unit {
        let payload: Array<UInt8> = "tailbound2".toArray()
        let m = buildMember(payload)
        let withTail = Array<UInt8>(m.size + 9, repeat: 0)
        var i: Int64 = 0
        while (i < m.size) { withTail[i] = m[i]; i += 1 }
        i = 0
        while (i < 9) { withTail[m.size + i] = 0x41 + UInt8(i % 26); i += 1 }
        @Assert(totalDecompressed(withTail), payload.size)
    }

    @TestCase
    func tail10BytesNonHeader(): Unit {
        let payload: Array<UInt8> = "tailbound3".toArray()
        let m = buildMember(payload)
        let withTail = Array<UInt8>(m.size + 10, repeat: 0)
        var i: Int64 = 0
        while (i < m.size) { withTail[i] = m[i]; i += 1 }
        i = 0
        while (i < 10) { withTail[m.size + i] = 0x4E + UInt8(i % 13); i += 1 }
        @Assert(totalDecompressed(withTail), payload.size)
    }

    @TestCase
    func tailMagicPrefixIncomplete(): Unit {
        let payload: Array<UInt8> = "tailbound4".toArray()
        let m = buildMember(payload)
        let prefix: Array<UInt8> = [0x1F, 0x8B, 0x08, 0x04, 0x00]
        let withTail = Array<UInt8>(m.size + 5, repeat: 0)
        var i: Int64 = 0
        while (i < m.size) { withTail[i] = m[i]; i += 1 }
        i = 0
        while (i < 5) { withTail[m.size + i] = prefix[i]; i += 1 }
        @Assert(totalDecompressed(withTail), payload.size)
    }

    @TestCase
    func tailValidHeaderNoBody(): Unit {
        let payload: Array<UInt8> = "tailbound5".toArray()
        let m = buildMember(payload)
        let fakeHdr: Array<UInt8> = [0x1F, 0x8B, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x03]
        let withTail = Array<UInt8>(m.size + 10, repeat: 0)
        var i: Int64 = 0
        while (i < m.size) { withTail[i] = m[i]; i += 1 }
        i = 0
        while (i < 10) { withTail[m.size + i] = fakeHdr[i]; i += 1 }
        @Assert(totalDecompressed(withTail), payload.size)
    }
}
