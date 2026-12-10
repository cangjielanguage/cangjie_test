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

import std.fs.*
import std.io.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestFsReaderGrowth {
    @TestCase
    func crossHandleAppendVisibleToOpenReader(): Unit {
        let dir = "./hlt_rgrow_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/b1.txt"
        File.writeTo(f, [48, 49, 50, 51, 52, 53, 54, 55, 56, 57])
        let r = File(f, OpenMode.Read)
        let b0 = Array<Byte>(16, repeat: 0)
        @Expect(r.read(b0), 10)
        File.appendTo(f, "AB".toArray())
        let b2 = Array<Byte>(4, repeat: 0)
        @Expect(r.read(b2), 2)
        @Expect(b2[0] == 65 && b2[1] == 66, true)
        r.close()
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func endRelativeSeekResolvesLiveEof(): Unit {
        let dir = "./hlt_rgrow_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/b2.txt"
        File.writeTo(f, [48, 49, 50, 51, 52, 53, 54, 55, 56, 57])
        let r = File(f, OpenMode.Read)
        r.seek(SeekPosition.End(0))
        File.appendTo(f, "XY".toArray())
        r.seek(SeekPosition.End(-2))
        let b = Array<Byte>(2, repeat: 0)
        @Expect(r.read(b), 2)
        @Expect(b[0] == 88 && b[1] == 89, true)
        r.close()
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func externalShrinkCollapsesReaderView(): Unit {
        let dir = "./hlt_rgrow_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/b3.txt"
        File.writeTo(f, [48, 49, 50, 51, 52, 53, 54, 55, 56, 57])
        let r = File(f, OpenMode.Read)
        let s = File(f, OpenMode.ReadWrite)
        s.setLength(0)
        s.close()
        @Expect(r.length, 0)
        let b = Array<Byte>(4, repeat: 0)
        @Expect(r.read(b), 0)
        r.close()
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func crossHandleWriteThroughImmediate(): Unit {
        let dir = "./hlt_rgrow_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/b4.txt"
        File.writeTo(f, "AAAA".toArray())
        let w = File(f, OpenMode.ReadWrite)
        let r = File(f, OpenMode.Read)
        w.write("BBBB".toArray())
        let b = Array<Byte>(4, repeat: 0)
        @Expect(r.read(b), 4)
        @Expect(b[0] == 66 && b[1] == 66 && b[2] == 66 && b[3] == 66, true)
        w.close()
        r.close()
        let _ = removeIfExists(dir, recursive: true)
    }
}
