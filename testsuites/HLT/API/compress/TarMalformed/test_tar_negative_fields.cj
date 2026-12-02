/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime License Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: neg_pax_uid.tar, neg_pax_gid.tar, neg_pax_mtime.tar, neg_pax_size.tar, neg_gnu_uid.tar, neg_gnu_gid.tar, neg_gnu_mtime.tar, neg_gnu_size.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import std.fs.*
import std.io.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func probeNeg(path: String): (String, Int64, Int64, Int64) {
    let buf = ByteBuffer()
    buf.write(File.readFrom(path))
    var kind = "OK"
    var uid: Int64 = -9999
    var gid: Int64 = -9999
    var size: Int64 = -9999
    try {
        for (r in TarReader(buf).iterator()) {
            uid = Int64(r.uid)
            gid = Int64(r.gid)
            size = r.size
        }
    } catch (e2: TarException) {
        kind = "TAREX"
    } catch (e2: Exception) {
        kind = "OTHER"
    }
    return (kind, uid, gid, size)
}

@Test
class TestTarNegativeFields {
    @TestCase
    func gnuNegativeUidReadsBack(): Unit {
        let (k, u, _, _) = probeNeg("neg_gnu_uid.tar")
        println("gnu-neg-uid: kind=${k} uid=${u}")
        @Assert(k, "OK")
        @Assert(u, -1)
    }

    @TestCase
    func gnuNegativeGidReadsBack(): Unit {
        let (k, _, g, _) = probeNeg("neg_gnu_gid.tar")
        println("gnu-neg-gid: kind=${k} gid=${g}")
        @Assert(k, "OK")
        @Assert(g, -1)
    }

    @TestCase
    func gnuNegativeMtimeStreamOk(): Unit {
        let (k, _, _, s) = probeNeg("neg_gnu_mtime.tar")
        println("gnu-neg-mtime: kind=${k} size=${s}")
        @Assert(k, "OK")
        @Assert(s, 8)
    }

    @TestCase
    func gnuNegativeSizeReadsBack(): Unit {
        let (k, _, _, s) = probeNeg("neg_gnu_size.tar")
        println("gnu-neg-size: kind=${k} size=${s}")
        @Assert(k, "OK")
        @Assert(s, -1)
    }

    @TestCase
    func paxNegativeUidReadsBack(): Unit {
        let (k, u, _, _) = probeNeg("neg_pax_uid.tar")
        println("pax-neg-uid: kind=${k} uid=${u}")
        @Assert(k, "OK")
        @Assert(u, -1)
    }

    @TestCase
    func paxNegativeGidReadsBack(): Unit {
        let (k, _, g, _) = probeNeg("neg_pax_gid.tar")
        println("pax-neg-gid: kind=${k} gid=${g}")
        @Assert(k, "OK")
        @Assert(g, -1)
    }

    @TestCase
    func paxNegativeSizeCleanReject(): Unit {
        let (k, _, _, _) = probeNeg("neg_pax_size.tar")
        println("pax-neg-size: kind=${k}")
        @Assert(k, "TAREX")
    }
}
