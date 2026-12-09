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

import std.collection.*
import std.concurrent.*
import std.fs.*
import std.io.*
import std.sync.*
import stdx.compress.tar.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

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

func decodeLen(arr: Array<UInt8>): (String, Int64, Int64) {
    var kind = "OK"
    var total: Int64 = 0
    var clean: Int64 = 1
    try {
        let d = DecompressInputStream(bufOf(arr), wrap: GzipFormat)
        let b = Array<UInt8>(1024, repeat: 0)
        while (true) {
            let n = d.read(b)
            if (n == 0) { break }
            total += n
            var i: Int64 = 0
            while (i < n) {
                if (b[i] != 65 && b[i] != 66) {
                    clean = 0
                }
                i += 1
            }
        }
        d.close()
    } catch (e: ZlibException) {
        kind = "ZLIBEX"
    } catch (e: Exception) {
        kind = "OTHER"
    }
    return (kind, total, clean)
}

@Test
class TestZlibConcurrencyRace {
    @TestCase
    func twoThreadsReadSameDecompressStream(): Unit {
        let payload = "race-shared-read-payload".toArray()
        let dis = DecompressInputStream(bufOf(gzipOf(payload)), wrap: GzipFormat)
        let sum = AtomicInt64(0)
        let other = AtomicInt64(0)
        let zlibex = AtomicInt64(0)
        let f1 = spawn {
            let b = Array<UInt8>(64, repeat: 0)
            while (true) {
                try {
                    let n = dis.read(b)
                    if (n == 0) { break }
                    let _ = sum.fetchAdd(n)
                } catch (e: ZlibException) {
                    let _ = zlibex.fetchAdd(1)
                    break
                } catch (e: Exception) {
                    let _ = other.fetchAdd(1)
                    break
                }
            }
        }
        let f2 = spawn {
            let b = Array<UInt8>(64, repeat: 0)
            while (true) {
                try {
                    let n = dis.read(b)
                    if (n == 0) { break }
                    let _ = sum.fetchAdd(n)
                } catch (e: ZlibException) {
                    let _ = zlibex.fetchAdd(1)
                    break
                } catch (e: Exception) {
                    let _ = other.fetchAdd(1)
                    break
                }
            }
        }
        f1.get()
        f2.get()
        dis.close()
        println("race-shared-read: sum=${sum.load()} payload=${payload.size} zlibex=${zlibex.load()} other=${other.load()}")
        @Assert(sum.load() <= Int64(payload.size), true)
        @Assert(other.load(), 0)
    }

    @TestCase
    func twoThreadsWriteSameCompressStream(): Unit {
        let gz = ByteBuffer()
        let cos = CompressOutputStream(gz, wrap: GzipFormat)
        let other = AtomicInt64(0)
        let a = Array<UInt8>(2048, repeat: 65)
        let b = Array<UInt8>(2048, repeat: 66)
        let f1 = spawn {
            try {
                cos.write(a)
            } catch (e: Exception) {
                let _ = other.fetchAdd(1)
            }
        }
        let f2 = spawn {
            try {
                cos.write(b)
            } catch (e: Exception) {
                let _ = other.fetchAdd(1)
            }
        }
        f1.get()
        f2.get()
        var closeKind = "OK"
        try {
            cos.close()
        } catch (e: ZlibException) {
            closeKind = "ZLIBEX"
        } catch (e: Exception) {
            closeKind = "OTHER"
        }
        let arr = Array<UInt8>(65536, repeat: 0)
        let n = gz.read(arr)
        let (k, total, clean) = decodeLen(arr[0..n])
        println("race-shared-write: close=${closeKind} decode=${k} total=${total}/4096 clean=${clean} other=${other.load()}")
        @Assert(other.load(), 0)
        @Assert(closeKind != "OTHER", true)
        @Assert(k != "OTHER", true)
        if (k == "OK") {
            @Assert(total, 4096)
            @Assert(clean, 1)
        }
    }

    @TestCase
    func closeWhileReadingConcurrent(): Unit {
        let payload = "close-race-payload-1234567890".toArray()
        let gz = gzipOf(payload)
        let dis = DecompressInputStream(bufOf(gz), wrap: GzipFormat)
        let ok = AtomicInt64(0)
        let zlibex = AtomicInt64(0)
        let ioex = AtomicInt64(0)
        let other = AtomicInt64(0)
        let f1 = spawn {
            let b = Array<UInt8>(32, repeat: 0)
            while (true) {
                try {
                    let n = dis.read(b)
                    if (n == 0) { break }
                    let _ = ok.fetchAdd(n)
                } catch (e: ZlibException) {
                    let _ = zlibex.fetchAdd(1)
                    break
                } catch (e: IOException) {
                    let _ = ioex.fetchAdd(1)
                    break
                } catch (e: Exception) {
                    let _ = other.fetchAdd(1)
                    break
                }
            }
        }
        let f2 = spawn {
            try {
                dis.close()
            } catch (e: Exception) {
                let _ = other.fetchAdd(1)
            }
        }
        f1.get()
        f2.get()
        println("race-close-read: okBytes=${ok.load()} zlibex=${zlibex.load()} ioex=${ioex.load()} other=${other.load()}")
        @Assert(other.load(), 0)
    }

    @TestCase
    func twoThreadsWriteSameTarWriter(): Unit {
        File.writeTo(Path("race_t1.txt"), "tar-race-one".toArray())
        File.writeTo(Path("race_t2.txt"), "tar-race-two".toArray())
        let buf = ByteBuffer()
        let w = TarWriter(buf, TarEntryFormat.Ustar)
        let tarex = AtomicInt64(0)
        let other = AtomicInt64(0)
        let f1 = spawn {
            try {
                w.write(Path("race_t1.txt"), entryName: "one.txt")
            } catch (e: TarException) {
                let _ = tarex.fetchAdd(1)
                println("race-tar write-ex TAREX: ${e.message}")
            } catch (e: Exception) {
                let _ = other.fetchAdd(1)
                println("race-tar write-ex OTHER: ${e.message}")
            }
        }
        let f2 = spawn {
            try {
                w.write(Path("race_t2.txt"), entryName: "two.txt")
            } catch (e: TarException) {
                let _ = tarex.fetchAdd(1)
                println("race-tar write-ex TAREX: ${e.message}")
            } catch (e: Exception) {
                let _ = other.fetchAdd(1)
                println("race-tar write-ex OTHER: ${e.message}")
            }
        }
        f1.get()
        f2.get()
        var finKind = "OK"
        var finMsg = ""
        try {
            w.finish()
        } catch (e: TarException) {
            finKind = "TAREX"
            finMsg = e.message
        } catch (e: Exception) {
            finKind = "OTHER"
            finMsg = e.message
        }
        var names = ArrayList<String>()
        var ok = true
        try {
            let arr = Array<UInt8>(65536, repeat: 0)
            let n = buf.read(arr)
            let r = TarReader(ByteBuffer(arr[0..n]))
            for (e in r.iterator()) {
                names.add(e.name)
                if (let Some(s) <- e.stream) {
                    let one = Array<UInt8>(256, repeat: 0)
                    while (true) {
                        let rn = s.read(one)
                        if (rn == 0) { break }
                    }
                }
            }
        } catch (e: Exception) {
            ok = false
        }
        removeIfExists(Path("race_t1.txt"))
        removeIfExists(Path("race_t2.txt"))
        let expected = 2 - Int64(tarex.load())
        println("race-tar: finish=${finKind}(${finMsg}) entries=${names.size}/${expected} intact=${ok} tarex=${tarex.load()} other=${other.load()}")
        @Assert(other.load(), 0)
        @Assert(finKind != "OTHER", true)
        if (finKind == "OK") {
            @Assert(ok, true)
            @Assert(names.size, expected)
        }
    }
}
