/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.io.*
import std.fs.*
import std.env.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

const LFS_B31: Int64 = 2147483648
const LFS_B32: Int64 = 4294967296

@Test
class TestIoR27LfsSeekBoundary {
    let p: String = "${getTempDirectory().join("cjhunt_hlt_lfs_seek.bin")}"

    @BeforeAll
    func setup(): Unit {
        let _ = removeIfExists(p)
        let w = File(p, OpenMode.Write)
        w.write("0123456789ABCDEF".toArray())
        w.close()
    }

    @AfterAll
    func cleanup(): Unit {
        let _ = removeIfExists(p)
    }

    @TestCase
    func seekBoundaryB31mReadEof(): Unit {
        let f = File(p, OpenMode.Read)
        let ret = f.seek(SeekPosition.Begin(LFS_B31 - 512))
        @Expect(ret, LFS_B31 - 512)
        @Expect(f.position, LFS_B31 - 512)
        let k = f.read(Array<Byte>(16, repeat: UInt8(0)))
        @Expect(k, 0)
        @Expect(f.length, 16)
        f.close()
    }

    @TestCase
    func seekBoundaryB31ReadEof(): Unit {
        let f = File(p, OpenMode.Read)
        let ret = f.seek(SeekPosition.Begin(LFS_B31))
        @Expect(ret, LFS_B31)
        @Expect(f.position, LFS_B31)
        let k = f.read(Array<Byte>(16, repeat: UInt8(0)))
        @Expect(k, 0)
        @Expect(f.length, 16)
        f.close()
    }

    @TestCase
    func seekBoundaryB32mReadEof(): Unit {
        let f = File(p, OpenMode.Read)
        let ret = f.seek(SeekPosition.Begin(LFS_B32 - 512))
        @Expect(ret, LFS_B32 - 512)
        @Expect(f.position, LFS_B32 - 512)
        let k = f.read(Array<Byte>(16, repeat: UInt8(0)))
        @Expect(k, 0)
        @Expect(f.length, 16)
        f.close()
    }

    @TestCase
    func seekBoundaryB32ReadEof(): Unit {
        let f = File(p, OpenMode.Read)
        let ret = f.seek(SeekPosition.Begin(LFS_B32))
        @Expect(ret, LFS_B32)
        @Expect(f.position, LFS_B32)
        let k = f.read(Array<Byte>(16, repeat: UInt8(0)))
        @Expect(k, 0)
        @Expect(f.length, 16)
        f.close()
    }

    @TestCase
    func freshHandleUntouchedByBoundarySeeks(): Unit {
        let f = File(p, OpenMode.Read)
        let _ = f.seek(SeekPosition.Begin(LFS_B32))
        let _ = f.read(Array<Byte>(8, repeat: UInt8(0)))
        f.close()
        let g = File(p, OpenMode.Read)
        @Expect(g.position, 0)
        @Expect(g.length, 16)
        let head = Array<Byte>(16, repeat: UInt8(0))
        let k = g.read(head)
        @Expect(k, 16)
        @Expect(String.fromUtf8(head), "0123456789ABCDEF")
        g.close()
    }
}
