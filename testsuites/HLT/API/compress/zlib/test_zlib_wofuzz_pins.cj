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
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

func makeGz(payload: Array<UInt8>): Array<UInt8> {
    let gz = ByteBuffer()
    let cw = CompressOutputStream(gz, wrap: GzipFormat, compressLevel: DefaultCompression)
    cw.write(payload)
    cw.close()
    return readToEnd(gz)
}

func flipped(src: Array<UInt8>, byteOffset: Int64): Array<UInt8> {
    let m = Array<UInt8>(src.size, repeat: 0)
    var i: Int64 = 0
    while (i < src.size) { m[i] = src[i]; i += 1 }
    m[byteOffset] = m[byteOffset] ^ 0x01
    return m
}

func feedViaWrite(arr: Array<UInt8>): String {
    var kind = "OK"
    try {
        let sink = ByteBuffer()
        let dw = DecompressOutputStream(sink, wrap: GzipFormat, bufLen: 512)
        var i: Int64 = 0
        while (i < arr.size) {
            let one = Array<UInt8>(1, repeat: arr[i])
            dw.write(one)
            i += 1
        }
        dw.close()
        let _ = readToEnd(sink)
    } catch (e: ZlibException) {
        kind = "ZLIBEX"
    } catch (e: Exception) {
        kind = "OTHER: " + e.message
    }
    return kind
}

func feedViaWriteReturnContent(arr: Array<UInt8>): Array<UInt8> {
    let sink = ByteBuffer()
    let dw = DecompressOutputStream(sink, wrap: GzipFormat, bufLen: 512)
    var i: Int64 = 0
    while (i < arr.size) {
        let one = Array<UInt8>(1, repeat: arr[i])
        dw.write(one)
        i += 1
    }
    dw.close()
    return readToEnd(sink)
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
class TestZlibWofuzzPins {
    @TestCase
    func mtimeHeaderFlipAcceptedContentIntact(): Unit {
        let payload: Array<UInt8> = "wofuzz-pin-mtime-0123456789\n".toArray()
        let gz = makeGz(payload)
        let mutated = flipped(gz, 4)  // mtime low byte, semantically ignored
        @Assert(feedViaWrite(mutated), "OK")
        @Assert(equals(feedViaWriteReturnContent(mutated), payload))
    }

    @TestCase
    func crcRegionFlipRejected(): Unit {
        let payload: Array<UInt8> = "wofuzz-pin-crc-0123456789\n".toArray()
        let gz = makeGz(payload)
        @Assert(feedViaWrite(flipped(gz, gz.size - 8)), "ZLIBEX")
    }

    @TestCase
    func isizeRegionFlipRejected(): Unit {
        let payload: Array<UInt8> = "wofuzz-pin-isize-0123456789\n".toArray()
        let gz = makeGz(payload)
        @Assert(feedViaWrite(flipped(gz, gz.size - 1)), "ZLIBEX")
    }
}
