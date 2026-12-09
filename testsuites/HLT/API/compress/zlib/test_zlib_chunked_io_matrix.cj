/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: alice29.txt
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

func compressTo(data: Array<UInt8>, wrap: WrapType, level: CompressLevel, bufLen: Int64): Array<UInt8> {
    let out = ByteBuffer()
    let cis = CompressInputStream(ByteBuffer(data), wrap: wrap, compressLevel: level, bufLen: bufLen)
    let b = Array<UInt8>(65536, repeat: 0)
    while (true) {
        let n = cis.read(b)
        if (n == 0) { break }
        out.write(b[0..n])
    }
    cis.close()
    return readToEnd(out)
}

func decompressWith(data: Array<UInt8>, wrap: WrapType, bufLen: Int64): Array<UInt8> {
    let dis = DecompressInputStream(ByteBuffer(data), wrap: wrap, bufLen: bufLen)
    let out = ByteBuffer()
    let b = Array<UInt8>(65536, repeat: 0)
    while (true) {
        let n = dis.read(b)
        if (n == 0) { break }
        out.write(b[0..n])
    }
    dis.close()
    return readToEnd(out)
}

func equals(a: Array<UInt8>, b: Array<UInt8>): Bool {
    if (a.size != b.size) { return false }
    var i: Int64 = 0
    while (i < a.size) {
        if (a[i] != b[i]) { return false }
        i += 1
    }
    return true
}

@Test
class TestZlibChunkedIO {
    @TestCase
    func decodeBufLenSweep(): Unit {
        let data = File.readFrom(Path("alice29.txt"))
        let gz = compressTo(data, GzipFormat, DefaultCompression, 512)
        let df = compressTo(data, DeflateFormat, DefaultCompression, 512)
        let sizes: Array<Int64> = [1, 2, 3, 7, 13, 64, 512, 65536]
        var allOk = true
        var i: Int64 = 0
        while (i < sizes.size) {
            if (!equals(decompressWith(gz, GzipFormat, sizes[i]), data)) { allOk = false; i = sizes.size }
            if (!equals(decompressWith(df, DeflateFormat, sizes[i]), data)) { allOk = false; i = sizes.size }
            if (allOk) { i += 1 }
        }
        @Assert(allOk)
    }

    @TestCase
    func encodeBufLenSweep(): Unit {
        let data = File.readFrom(Path("alice29.txt"))
        let sizes: Array<Int64> = [1, 2, 3, 7, 13, 64, 512, 65536]
        var allOk = true
        var i: Int64 = 0
        while (i < sizes.size) {
            let gz = compressTo(data, GzipFormat, BestCompression, sizes[i])
            if (!equals(decompressWith(gz, GzipFormat, 512), data)) { allOk = false; i = sizes.size }
            if (allOk) { i += 1 }
        }
        @Assert(allOk)
    }

    @TestCase
    func tinyWriteChunksWithFlush(): Unit {
        let data = File.readFrom(Path("alice29.txt"))
        let out = ByteBuffer()
        let cw = CompressOutputStream(out, wrap: GzipFormat, compressLevel: DefaultCompression, bufLen: 3)
        var i: Int64 = 0
        while (i < data.size) {
            let one = Array<UInt8>(1, repeat: data[i])
            cw.write(one)
            if (i % 97 == 0) { cw.flush() }
            i += 1
        }
        cw.close()
        let gz = readToEnd(out)
        @Assert(equals(decompressWith(gz, GzipFormat, 512), data))
    }

    @TestCase
    func tinyFeedDecompressOut(): Unit {
        let data = File.readFrom(Path("alice29.txt"))
        let gz = compressTo(data, GzipFormat, DefaultCompression, 512)
        let out = ByteBuffer()
        let dw = DecompressOutputStream(out, wrap: GzipFormat, bufLen: 7)
        var i: Int64 = 0
        while (i < gz.size) {
            let one = Array<UInt8>(1, repeat: gz[i])
            dw.write(one)
            i += 1
        }
        dw.close()
        @Assert(equals(readToEnd(out), data))
    }
}
