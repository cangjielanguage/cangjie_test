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

import std.collection.*
import std.io.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*
import std.concurrent.*
import std.sync.*

func roundtrip(payload: Array<UInt8>, wrap: WrapType): Bool {
    let gz = ByteBuffer()
    let cw = CompressOutputStream(gz, wrap: wrap)
    cw.write(payload)
    cw.close()
    let a = Array<UInt8>(payload.size + 65536, repeat: 0)
    let n = gz.read(a)
    let out = ByteBuffer()
    let d = DecompressOutputStream(out, wrap: wrap)
    d.write(a[0..n])
    d.close()
    return readToEnd(out) == payload
}

@Test
class TestZlibConcurrency {
    @TestCase
    func parallelRoundtrips400(): Unit {
        let failures = AtomicInt64(0)
        let futures = ArrayList<Future<Unit>>()
        var w: Int64 = 0
        while (w < 8) {
            let wid = w
            futures.add(spawn {
                var i: Int64 = 0
                while (i < 25) {
                    let tag: UInt8 = UInt8(65 + wid)
                    let payload = Array<UInt8>(4096 + wid * 512, {k => UInt8((tag + UInt8(k % 61)) % 251)})
                    if (!roundtrip(payload, GzipFormat) || !roundtrip(payload, DeflateFormat)) {
                        let _ = failures.fetchAdd(1)
                    }
                    i += 1
                }
            })
            w += 1
        }
        for (f in futures) {
            f.get()
        }
        println("C1 8 workers x 25 iters x 2 wraps: failures=${failures.load()}")
        @Assert(failures.load(), 0)
    }

    @TestCase
    func parallelGarbageErrorConsistency(): Unit {
        let garbage = Array<UInt8>(1024, {i => UInt8((i * 37 + 11) % 251)})
        let dataInvalid = AtomicInt64(0)
        let unexpected = AtomicInt64(0)
        let futures = ArrayList<Future<Unit>>()
        var w: Int64 = 0
        while (w < 6) {
            futures.add(spawn {
                var i: Int64 = 0
                while (i < 8) {
                    try {
                        let out = ByteBuffer()
                        let d = DecompressOutputStream(out, wrap: GzipFormat)
                        d.write(garbage)
                        d.close()
                        let _ = unexpected.fetchAdd(1)
                    } catch (e: ZlibException) {
                        if (e.message.contains("ZLIB_DATA_INVALID")) {
                            let _ = dataInvalid.fetchAdd(1)
                        } else {
                            let _ = unexpected.fetchAdd(1)
                        }
                    } catch (e: Exception) {
                        let _ = unexpected.fetchAdd(1)
                    }
                    i += 1
                }
            })
            w += 1
        }
        for (f in futures) {
            f.get()
        }
        println("C2 parallel garbage: dataInvalid=${dataInvalid.load()} unexpected=${unexpected.load()}")
        @Assert(dataInvalid.load(), 48)
        @Assert(unexpected.load(), 0)
    }
}
