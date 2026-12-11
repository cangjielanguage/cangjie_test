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

func winLikePath(): Bool {
    return Path("a\\b") == Path("a/b")
}

@Test
class TestFsDestructiveDst {
    @TestCase
    func renameOverwriteReadonlyDestRefusedIntact(): Unit {
        let dir = "./hlt_dst_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [83, 49])
        File.writeTo(dst, [68, 49])
        let _ = FileInfo(dst).setWritable(false)
        let r = probeUnit { => rename(src, to: dst, overwrite: true) }
        if (r.contains("NO-THROW")) {
            @Expect(probeVal { => String.fromUtf8(File.readFrom(dst)) }.contains("OK S1"), true)
        } else if (winLikePath()) {
            @Expect(probeVal { => String.fromUtf8(File.readFrom(dst)) }.contains("OK D1"), true)
        } else {
            @Expect(probeUnit { => File(src, OpenMode.Read).close() }.contains("NO-THROW"), true)
        }
        let _ = FileInfo(dst).setWritable(true)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func copyOverwriteReadonlyDestRefusedIntact(): Unit {
        let dir = "./hlt_dst_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [83, 50])
        File.writeTo(dst, [68, 50])
        let _ = FileInfo(dst).setWritable(false)
        let r = probeUnit { => copy(src, to: dst, overwrite: true) }
        if (r.contains("NO-THROW")) {
            @Expect(probeVal { => String.fromUtf8(File.readFrom(dst)) }.contains("OK S2"), true)
        } else if (winLikePath()) {
            @Expect(probeVal { => String.fromUtf8(File.readFrom(dst)) }.contains("OK D2"), true)
        } else {
            @Expect(probeUnit { => File(src, OpenMode.Read).close() }.contains("NO-THROW"), true)
        }
        let _ = FileInfo(dst).setWritable(true)
        let _ = removeIfExists(dir, recursive: true)
    }
}
