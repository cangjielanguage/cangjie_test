/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime License Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: mal_pax_len_lie.tar, mal_pax_len_nondigit.tar, mal_pax_no_newline.tar, mal_pax_size_huge.tar, mal_longlink_break.tar, mal_size_octal_huge.tar, mal_pax_size_negative.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import std.fs.*
import std.io.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func probeMal(path: String): (String, Int64) {
    let buf = ByteBuffer()
    buf.write(File.readFrom(path))
    var kind = "OK"
    var entries: Int64 = 0
    try {
        for (r in TarReader(buf).iterator()) {
            entries += 1
        }
    } catch (e2: TarException) {
        kind = "TAREX"
    } catch (e2: Exception) {
        kind = "OTHER"
    }
    return (kind, entries)
}

@Test
class TestTarPaxMalformed {
    @TestCase
    func paxLenLieContained(): Unit {
        let (k, _) = probeMal("mal_pax_len_lie.tar")
        @Assert(k, "TAREX")
    }

    @TestCase
    func paxLenNondigitContained(): Unit {
        let (k, _) = probeMal("mal_pax_len_nondigit.tar")
        @Assert(k, "TAREX")
    }

    @TestCase
    func paxNoNewlineContained(): Unit {
        let (k, _) = probeMal("mal_pax_no_newline.tar")
        @Assert(k, "TAREX")
    }

    @TestCase
    func paxSizeHugeContained(): Unit {
        let (k, _) = probeMal("mal_pax_size_huge.tar")
        @Assert(k, "TAREX")
    }

    @TestCase
    func sizeOctalHugeContained(): Unit {
        let (k, _) = probeMal("mal_size_octal_huge.tar")
        @Assert(k, "TAREX")
    }

    @TestCase
    func paxSizeNegativeContained(): Unit {
        let (k, _) = probeMal("mal_pax_size_negative.tar")
        @Assert(k, "TAREX")
    }

    @TestCase
    func longlinkBreakSignals(): Unit {
        let (k, e) = probeMal("mal_longlink_break.tar")
        println("longlink-break: kind=${k} entries=${e}")
        @Assert(k != "OK", true)
    }
}
