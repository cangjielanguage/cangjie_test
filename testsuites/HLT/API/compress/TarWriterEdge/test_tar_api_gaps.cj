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
import std.time.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

@When[os == "Windows"]
@Test
class TestTarApiGaps {
    @TestCase
    func gnuTarEntryAccessChangeTimeReadable(): Unit {
        File.writeTo(Path("gap_src.txt"), "api-gap-probe".toArray())
        let g = GnuTarEntry(Path("gap_src.txt"))
        let at = g.accessTime
        let ct = g.changeTime
        let mt = g.modificationTime
        @Assert(at.year >= 2025)
        @Assert(ct.year >= 2025)
        @Assert(mt.year >= 2025)
        removeIfExists(Path("gap_src.txt"))
    }

    @TestCase
    func ustarEntryUserNameGroupNameEmptyOnWindows(): Unit {
        File.writeTo(Path("gap_src2.txt"), "owner-probe".toArray())
        let p = UstarTarEntry(Path("gap_src2.txt"))
        @Assert(p.userName, "")
        @Assert(p.groupName, "")
        removeIfExists(Path("gap_src2.txt"))
    }

    @TestCase
    func v7TarEntryConstructorRoundtrip(): Unit {
        File.writeTo(Path("gap_src3.txt"), "api-gap-probe".toArray())
        let v = V7TarEntry(Path("gap_src3.txt"))
        let buf = ByteBuffer()
        let w = TarWriter(buf, TarEntryFormat.V7)
        w.write(v)
        w.finish()
        let arr = readToEnd(buf)
        var name = ""
        var size: Int64 = -1
        for (e in TarReader(ByteBuffer(arr)).iterator()) {
            name = e.name
            size = e.size
        }
        @Assert(name, "gap_src3.txt")
        @Assert(size, 13)
        removeIfExists(Path("gap_src3.txt"))
    }

    @TestCase
    func fromFlagKnownTypeflags(): Unit {
        @Assert(TarEntryType.fromFlag(0x30), TarEntryType.RegularFile)
        @Assert(TarEntryType.fromFlag(0x35), TarEntryType.Directory)
        @Assert(TarEntryType.fromFlag(0x32), TarEntryType.Symlink)
        @Assert(TarEntryType.fromFlag(0x31), TarEntryType.HardLink)
        @Assert(TarEntryType.fromFlag(0x37), TarEntryType.ContiguousFile)
    }

    @TestCase
    func fromFlagPaxHeaderTypes(): Unit {
        @Assert(TarEntryType.fromFlag(0x67), TarEntryType.GlobalExtendedHeader)
        @Assert(TarEntryType.fromFlag(0x78), TarEntryType.ExtendedHeader)
    }

    @TestCase
    func fromFlagNulAndUnknownWrapper(): Unit {
        @Assert(TarEntryType.fromFlag(0x00), TarEntryType.V7RegularFile)
        let u = TarEntryType.fromFlag(99)
        @Assert(u.toString(), "TarEntryType.Unknown(99)")
    }
}
