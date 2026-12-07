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
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func nameOf(len: Int64): String {
    return "H" + String.fromUtf8(Array<UInt8>(len - 2, repeat: UInt8(120))) + "E"
}

func writeReadName(fmt: TarEntryFormat, len: Int64): (String, String) {
    File.writeTo(Path("wrc_src.txt"), "x".toArray())
    let buf = ByteBuffer()
    let w = TarWriter(buf, fmt)
    var kind = "OK"
    var got = "<none>"
    try {
        w.write(Path("wrc_src.txt"), entryName: nameOf(len))
        w.finish()
        buf.seek(Begin(0))
        for (r in TarReader(buf).iterator()) {
            got = r.name
        }
    } catch (e2: TarException) {
        kind = "TAREX"
    } catch (e2: Exception) {
        kind = "OTHER"
    }
    removeIfExists(Path("wrc_src.txt"))
    return (kind, got)
}

@Test
class TestTarWriteReadClosure {
    @TestCase
    func gnuLongname255Roundtrip(): Unit {
        let (k, got) = writeReadName(TarEntryFormat.Gnu, 255)
        println("gnu-255: kind=${k} gotLen=${got.size}")
        @Assert(k, "OK")
        @Assert(got.size, 255)
    }

    @TestCase
    func gnuLongname500Roundtrip(): Unit {
        let (k, got) = writeReadName(TarEntryFormat.Gnu, 500)
        println("gnu-500: kind=${k} gotLen=${got.size}")
        @Assert(k, "OK")
        @Assert(got.size, 500)
    }

    @TestCase
    func paxLongname500Roundtrip(): Unit {
        let (k, got) = writeReadName(TarEntryFormat.Pax, 500)
        println("pax-500: kind=${k} gotLen=${got.size}")
        @Assert(k, "OK")
        @Assert(got.size, 500)
    }

    @TestCase
    func v7OverlongRejected(): Unit {
        let (k, got) = writeReadName(TarEntryFormat.V7, 101)
        println("v7-101: kind=${k}")
        @Assert(k, "TAREX")
    }
}
