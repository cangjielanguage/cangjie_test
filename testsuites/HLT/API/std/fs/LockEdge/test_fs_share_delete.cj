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

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func probeVal<T>(body: () -> T): String where T <: ToString {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

@Test
class TestFsShareDelete {
    @TestCase
    func renameOntoOwnOpenDestLandsOrphan(): Unit {
        let dir = "./hlt_shdel_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [83, 52])
        File.writeTo(dst, [68, 52, 68, 52])
        let hold = File(dst, OpenMode.ReadWrite)
        @Expect(probeUnit { => rename(src, to: dst, overwrite: true) }.contains("NO-THROW"), true)
        @Expect(FileInfo(dst).size, 2)
        @Expect(hold.length, 4)
        let b = Array<Byte>(8, repeat: 0)
        hold.seek(SeekPosition.Begin(0))
        @Expect(hold.read(b), 4)
        hold.close()
        @Expect(FileInfo(dst).size, 2)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func renameOwnOpenSourceSucceeds(): Unit {
        let dir = "./hlt_shdel_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [83, 53])
        let hold = File(src, OpenMode.ReadWrite)
        @Expect(probeUnit { => rename(src, to: dst) }.contains("NO-THROW"), true)
        @Expect(exists(src), false)
        @Expect(exists(dst), true)
        let b = Array<Byte>(2, repeat: 0)
        hold.seek(SeekPosition.Begin(0))
        @Expect(hold.read(b), 2)
        hold.close()
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func copyOverwriteOwnOpenDestRawWin32Parity(): Unit {
        let dir = "./hlt_shdel_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [83, 54])
        File.writeTo(dst, [68, 54])
        let hold = File(dst, OpenMode.ReadWrite)
        @Expect(probeUnit { => copy(src, to: dst, overwrite: true) }.contains("NO-THROW"), true)
        hold.close()
        @Expect(FileInfo(dst).size, 2)
        let _ = removeIfExists(dir, recursive: true)
    }
}
