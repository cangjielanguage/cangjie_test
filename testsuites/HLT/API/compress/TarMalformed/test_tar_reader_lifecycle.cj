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

func makeTarFile(path: String): Unit {
    File.writeTo(Path("reuse_src.txt"), "reuse-payload".toArray())
    let buf = ByteBuffer()
    let w = TarWriter(buf, TarEntryFormat.Ustar)
    w.write(File(Path("reuse_src.txt"), Read).info, entryName: "reuse_src.txt")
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
class TestTarReaderLifecycle {
    @TestCase
    func doubleCloseIsIdempotent(): Unit {
        makeTarFile("life_probe.tar")
        let r = TarReader(File("life_probe.tar", Read))
        @Assert(drainCount(r), 1)
        r.close()
        r.close()
        @Assert(r.isClosed(), true)
    }

    @TestCase
    func iterateAfterCloseThrowsTarException(): Unit {
        makeTarFile("life_probe2.tar")
        let r = TarReader(File("life_probe2.tar", Read))
        @Assert(drainCount(r), 1)
        r.close()
        var kind = "OK"
        try {
            let _ = drainCount(r)
        } catch (e: TarException) {
            kind = "TAREX"
        } catch (e: Exception) {
            kind = "OTHER: " + e.message
        }
        @Assert(kind, "TAREX")
    }

    @TestCase
    func byteBufferSecondIteratorSilentlyEmpty(): Unit {
        makeTarFile("life_probe3.tar")
        let data = File.readFrom(Path("life_probe3.tar"))
        let buf = ByteBuffer()
        buf.write(data)
        let r = TarReader(buf)
        @Assert(drainCount(r), 1)
        var second: Int64 = 0
        var escaped = false
        try {
            for (e in r.iterator()) { second += 1 }
        } catch (e: Exception) {
            escaped = true
        }
        @Assert(second, 0)
        @Assert(escaped, false)
    }
}
