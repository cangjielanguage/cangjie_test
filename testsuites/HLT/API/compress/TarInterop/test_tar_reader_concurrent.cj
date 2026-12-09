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
import std.sync.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func makeMultiTar(path: String, n: Int64): Unit {
    File.writeTo(Path("cc_src.txt"), "payload-content".toArray())
    let buf = ByteBuffer()
    let w = TarWriter(buf, TarEntryFormat.Ustar)
    var i: Int64 = 0
    while (i < n) {
        w.write(File(Path("cc_src.txt"), Read).info, entryName: "entry_${i}.txt")
        i += 1
    }
    w.finish()
    File.writeTo(Path(path), readToEnd(buf))
}

func drainCount<T>(r: TarReader<T>): Int64 where T <: InputStream {
    var c: Int64 = 0
    for (e in r.iterator()) {
        c += 1
        if (let Some(s) <- e.stream) {
            let b = Array<UInt8>(4096, repeat: 0)
            while (true) { let n = s.read(b); if (n == 0) { break } }
        }
    }
    return c
}

@Test
class TestTarReaderConcurrent {
    @TestCase
    func independentReadersConcurrentClean(): Unit {
        makeMultiTar("cc_multi.tar", 5)
        let c1 = AtomicInt64(-1)
        let c2 = AtomicInt64(-1)
        let esc = ArrayList<String>()
        let f1 = spawn {
            try { c1.store(drainCount(TarReader(File("cc_multi.tar", Read)))) }
            catch (e: Exception) { esc.add("T1: " + e.message) }
        }
        let f2 = spawn {
            try { c2.store(drainCount(TarReader(File("cc_multi.tar", Read)))) }
            catch (e: Exception) { esc.add("T2: " + e.message) }
        }
        f1.get()
        f2.get()
        @Assert(esc.size, 0)
        @Assert(c1.load(), 5)
        @Assert(c2.load(), 5)
    }

    @TestCase
    func sameReaderConcurrentNoTearNoOtherEscape(): Unit {
        makeMultiTar("cc_multi2.tar", 5)
        let shared = TarReader(File("cc_multi2.tar", Read))
        let cA = AtomicInt64(0)
        let cB = AtomicInt64(0)
        let otherEsc = AtomicInt64(0)
        let tarex = AtomicInt64(0)
        let g1 = spawn {
            try {
                var c: Int64 = 0
                for (e in shared.iterator()) { c += 1 }
                cA.store(c)
            } catch (e: TarException) { tarex.store(1) }
            catch (e: Exception) { otherEsc.store(1) }
        }
        let g2 = spawn {
            try {
                var c: Int64 = 0
                for (e in shared.iterator()) { c += 1 }
                cB.store(c)
            } catch (e: TarException) { tarex.store(1) }
            catch (e: Exception) { otherEsc.store(1) }
        }
        g1.get()
        g2.get()
        @Assert(otherEsc.load(), 0)
        @Assert(cA.load() + cB.load(), 5)
        @Assert(tarex.load() + 1, 1)
    }
}
