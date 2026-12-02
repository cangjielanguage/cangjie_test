/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime License Exception.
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

func makePayload(kind: String): Array<UInt8> {
    if (kind == "one") {
        return [0x7F]
    }
    if (kind == "cjk") {
        let unit = "仓颉 compress 中文压缩测试 Matrix case 0123456789。".toArray()
        let n: Int64 = 300
        let out = Array<UInt8>(unit.size * n, repeat: 0)
        var i: Int64 = 0
        while (i < n) {
            var k: Int64 = 0
            while (k < unit.size) {
                out[i * unit.size + k] = unit[k]
                k += 1
            }
            i += 1
        }
        return out
    }
    if (kind == "pattern") {
        return Array<UInt8>(65536, {i => UInt8(65 + (i % 23))})
    }
    if (kind == "zeros") {
        return Array<UInt8>(65536, repeat: 0)
    }
    if (kind == "ramp") {
        return Array<UInt8>(102400, {i => UInt8((i * 7 + 13) % 251)})
    }
    if (kind == "allbytes") {
        return Array<UInt8>(65536, {i => UInt8(i % 256)})
    }
    throw IllegalArgumentException("unknown payload kind ${kind}")
}

func chunkedRoundtrip(payload: Array<UInt8>, wrap: WrapType, level: CompressLevel, bufLen: Int64): Bool {
    let gz = ByteBuffer()
    let cw = CompressOutputStream(gz, wrap: wrap, compressLevel: level, bufLen: bufLen)
    var i: Int64 = 0
    while (i < payload.size) {
        let end = if (i + 4096 < payload.size) { i + 4096 } else { payload.size }
        cw.write(payload[i..end])
        i += 4096
    }
    cw.close()
    gz.seek(Begin(0))
    let out = ByteBuffer()
    let d = DecompressOutputStream(out, wrap: wrap, bufLen: bufLen)
    let rb = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = gz.read(rb)
        if (n == 0) { break }
        d.write(rb[0..n])
    }
    d.close()
    let got = readToEnd(out)
    if (got.size != payload.size) {
        return false
    }
    var k: Int64 = 0
    while (k < payload.size) {
        if (got[k] != payload[k]) { return false }
        k += 1
    }
    return true
}

@Test[
    kind in ["one", "cjk", "pattern", "zeros", "ramp", "allbytes"],
    wrap in [GzipFormat, DeflateFormat],
    level in [BestSpeed, DefaultCompression, BestCompression]
]
func matrixRoundtrip(kind: String, wrap: WrapType, level: CompressLevel): Unit {
    let payload = makePayload(kind)
    let ok = chunkedRoundtrip(payload, wrap, level, 8192)
    @Assert(ok, true)
}

@Test[
    kind in ["pattern", "cjk"],
    bufLen in [1, 1024, 1048576]
]
func bufLenRoundtrip(kind: String, bufLen: Int64): Unit {
    let payload = makePayload(kind)
    let ok = chunkedRoundtrip(payload, GzipFormat, DefaultCompression, bufLen)
    @Assert(ok, true)
}
