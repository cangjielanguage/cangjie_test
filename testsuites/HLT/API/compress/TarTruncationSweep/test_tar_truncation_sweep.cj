/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: gnu.tar, m_ustar.tar, pax.tar, simple.tar, test_compat_gtar_1.tar, trailing-slash.tar, ustar.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.collection.*
import std.fs.*
import std.io.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func sliceBytes(a: Array<UInt8>, n: Int64): Array<UInt8> {
    if (n >= a.size) { return a }
    let out = Array<UInt8>(n, repeat: 0)
    var i: Int64 = 0
    while (i < n) { out[i] = a[i]; i += 1 }
    return out
}

func decodeTar(bytes: Array<UInt8>): (String, Int64, Int64) {
    var kind = "OK"
    var count: Int64 = 0
    var total: Int64 = 0
    try {
        let r = TarReader(ByteBuffer(bytes))
        for (e in r.iterator()) {
            count += 1
            if (let Some(s) <- e.stream) {
                let one = Array<UInt8>(8192, repeat: 0)
                while (true) {
                    let n = s.read(one)
                    if (n == 0) { break }
                    total += n
                }
            }
        }
    } catch (e: TarException) {
        kind = "TAREX"
    } catch (e: Exception) {
        kind = "OTHER"
    }
    return (kind, count, total)
}

func buildSourceFiles(): Unit {
    let p1 = Path("ts_a.txt")
    let p2 = Path("ts_b.bin")
    let p3 = Path("ts_c.txt")
    File.writeTo(p1, "small-payload".toArray())
    File.writeTo(p2, Array<UInt8>(5120, {i => UInt8((i * 17 + 3) % 256)}))
    File.writeTo(p3, "tiny".toArray())
    let dir = Path("ts_dir")
    removeIfExists(dir, recursive: true)
    Directory.create(dir)
    File.writeTo(Path("ts_dir/inner.txt"), "nested".toArray())
}

func removeSourceFiles(): Unit {
    removeIfExists(Path("ts_a.txt"))
    removeIfExists(Path("ts_b.bin"))
    removeIfExists(Path("ts_c.txt"))
    removeIfExists(Path("ts_dir"), recursive: true)
}

func buildArchive(format: TarEntryFormat, longName!: Bool = false, withDir!: Bool = true): Array<UInt8> {
    let buf = ByteBuffer()
    let w = TarWriter(buf, format)
    w.write(Path("ts_a.txt"), entryName: "alpha.txt")
    w.write(Path("ts_b.bin"), entryName: "bulk.bin")
    if (withDir) {
        w.write(Path("ts_dir"), entryName: "subdir/")
        w.write(Path("ts_dir/inner.txt"), entryName: "subdir/inner.txt")
    }
    if (longName) {
        let long = "deep/dir-path-for-format-checking/that-exceeds-classic-length-limit/name-with-padding.txt"
        w.write(Path("ts_c.txt"), entryName: long)
    }
    w.write(Path("ts_c.txt"), entryName: "gamma.txt")
    w.finish()
    return readToEnd(buf)
}

let CORPUS_FILES: Array<String> = ["ustar.tar", "gnu.tar", "pax.tar", "trailing-slash.tar", "simple.tar", "test_compat_gtar_1.tar", "m_ustar.tar"]

func sweepArchive(name: String, full: Array<UInt8>, grid!: Int64 = 512, verboseEvery!: Int64 = 0): (Int64, Int64, Int64, Int64, Array<Int64>) {
    let (_, bCount, bBytes) = decodeTar(full)
    var others: Int64 = 0
    var okCount: Int64 = 0
    var tarexCount: Int64 = 0
    var silent: Int64 = 0
    var silentCuts = ArrayList<Int64>()
    var cut: Int64 = 0
    while (cut < full.size) {
        let part = sliceBytes(full, cut)
        let (k, c, t) = decodeTar(part)
        if (k == "OTHER") {
            others += 1
            println("[OTHER] ${name} cut=${cut}")
        }
        if (k == "OK") {
            okCount += 1
            if (c > bCount || t > bBytes) {
                others += 1
                println("[PHANTOM] ${name} cut=${cut} cnt=${c}/${bCount} bytes=${t}/${bBytes}")
            }
            let aligned = cut % grid
            if (aligned != 0 && t < bBytes) {
                silent += 1
                silentCuts.add(cut)
            }
        }
        if (k == "TAREX") { tarexCount += 1 }
        if (verboseEvery > 0 && cut % verboseEvery == 0) {
            println("${name} cut=${cut} kind=${k} cnt=${c}/${bCount} bytes=${t}/${bBytes}")
        }
        cut += grid
    }
    return (others, okCount, tarexCount, silent, silentCuts.toArray())
}

@Test
class TestTarTruncationSweep {
    @TestCase
    func generatedMatrix512Grid(): Unit {
        buildSourceFiles()
        var totalOthers: Int64 = 0
        for (f in [TarEntryFormat.V7, TarEntryFormat.Ustar, TarEntryFormat.Gnu, TarEntryFormat.Pax]) {
            let full = buildArchive(f)
            let (others, okCount, tarexCount, silent, _) = sweepArchive("gen-${f}", full)
            println("gen-${f}: size=${full.size} ok=${okCount} tarex=${tarexCount} other=${others} silentNonAligned=${silent}")
            totalOthers += others
        }
        removeSourceFiles()
        @Assert(totalOthers, 0)
    }

    @TestCase
    func longNameVariants512Grid(): Unit {
        buildSourceFiles()
        var totalOthers: Int64 = 0
        for (f in [TarEntryFormat.Gnu, TarEntryFormat.Pax]) {
            let full = buildArchive(f, longName: true)
            let (others, okCount, tarexCount, silent, _) = sweepArchive("long-${f}", full)
            println("long-${f}: size=${full.size} ok=${okCount} tarex=${tarexCount} other=${others} silentNonAligned=${silent}")
            totalOthers += others
        }
        removeSourceFiles()
        @Assert(totalOthers, 0)
    }

    @TestCase
    func byteLevelSweepSmallArchive(): Unit {
        buildSourceFiles()
        let full = buildArchive(TarEntryFormat.Ustar, withDir: false)
        removeSourceFiles()
        let (bKind, bCount, bBytes) = decodeTar(full)
        @Assert(bKind, "OK")
        var others: Int64 = 0
        var okCount: Int64 = 0
        var tarexCount: Int64 = 0
        var cut: Int64 = 0
        while (cut < full.size) {
            let (k, c, t) = decodeTar(sliceBytes(full, cut))
            if (k == "OTHER") {
                others += 1
                println("[OTHER] byte-sweep cut=${cut}")
            }
            if (k == "OK") {
                okCount += 1
                if (c > bCount || t > bBytes) {
                    others += 1
                    println("[PHANTOM] byte-sweep cut=${cut} cnt=${c} bytes=${t}")
                }
            }
            if (k == "TAREX") { tarexCount += 1 }
            cut += 1
        }
        println("byte-sweep ustar-noDir size=${full.size}: ok=${okCount} tarex=${tarexCount} other=${others} baseline=${bCount}/${bBytes}")
        @Assert(others, 0)
    }

    @TestCase
    func realCorpus512Grid(): Unit {
        var totalOthers: Int64 = 0
        for (f in CORPUS_FILES) {
            let full = File.readFrom(Path(f))
            let (bKind, bCount, bBytes) = decodeTar(full)
            let (others, okCount, tarexCount, silent, silentCuts) = sweepArchive(f, full)
            println("${f}: size=${full.size} baseline=${bKind}/${bCount}/${bBytes} ok=${okCount} tarex=${tarexCount} other=${others} silentNonAligned=${silent} cuts=${silentCuts}")
            totalOthers += others
        }
        @Assert(totalOthers, 0)
    }
}
