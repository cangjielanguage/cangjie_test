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

import std.fs.*
import std.io.*
import stdx.compress.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestTarIssueRegressions {
    @TestCase
    func paxNegativeUidGidRoundtrip(): Unit {
        File.writeTo(Path("tur_a.txt"), "x".toArray())
        let buf = ByteBuffer()
        let w = TarWriter(buf, TarEntryFormat.Pax)
        let e = PaxTarEntry(Path("tur_a.txt"))
        e.uid = -1
        e.gid = -1
        w.write(e)
        w.finish()
        var uid: Int64 = -9999
        var kind = "OK"
        try {
            for (r in TarReader(buf).iterator()) {
                uid = Int64(r.uid)
            }
        } catch (e2: TarException) {
            kind = "TAREX"
        } catch (e2: Exception) {
            kind = "OTHER"
        }
        println("pax neg: kind=${kind} uid=${uid}")
        removeIfExists(Path("tur_a.txt"))
        @Assert(kind, "OK")
        @Assert(uid, -1)
    }

    @TestCase
    func paxBigUidViaPaxRecord(): Unit {
        File.writeTo(Path("tur_b.txt"), "x".toArray())
        let buf = ByteBuffer()
        let w = TarWriter(buf, TarEntryFormat.Pax)
        let e = PaxTarEntry(Path("tur_b.txt"))
        e.uid = 2147483647
        var uid: Int64 = -9999
        var kind = "OK"
        try {
            w.write(e)
            w.finish()
            for (r in TarReader(buf).iterator()) {
                uid = Int64(r.uid)
            }
        } catch (e2: TarException) {
            kind = "TAREX"
        } catch (e2: Exception) {
            kind = "OTHER"
        }
        println("pax big uid: kind=${kind} uid=${uid}")
        removeIfExists(Path("tur_b.txt"))
        @Assert(kind, "OK")
        @Assert(uid, 2147483647)
    }

    @TestCase
    func gnuNegativeUidRoundtrip(): Unit {
        File.writeTo(Path("tur_c.txt"), "x".toArray())
        let buf = ByteBuffer()
        let w = TarWriter(buf, TarEntryFormat.Gnu)
        let e = GnuTarEntry(Path("tur_c.txt"))
        e.uid = -1
        w.write(e)
        w.finish()
        var uid: Int64 = -9999
        var kind = "OK"
        try {
            for (r in TarReader(buf).iterator()) {
                uid = Int64(r.uid)
            }
        } catch (e2: TarException) {
            kind = "TAREX"
        } catch (e2: Exception) {
            kind = "OTHER"
        }
        println("gnu neg: kind=${kind} uid=${uid}")
        removeIfExists(Path("tur_c.txt"))
        @Assert(kind, "OK")
        @Assert(uid, -1)
    }
}
