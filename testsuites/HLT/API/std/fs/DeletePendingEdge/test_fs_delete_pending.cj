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

@Test
class TestFsDeletePending {
    @TestCase
    func deletePendingJudgmentChannelsAgree(): Unit {
        let dir = "./hlt_delpend_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/pending.txt"
        File.writeTo(f, [48, 49, 50])
        let h = File(f, OpenMode.ReadWrite)
        @Expect(probeUnit { => remove(f) }.contains("NO-THROW"), true)
        @Expect(exists(f), false)
        @Expect(probeUnit { => FileInfo(f).size }.contains("THROW"), true)
        @Expect(Directory.readFrom(dir).size, 0)
        @Expect(probeUnit { => File(f, OpenMode.Read).close() }.contains("THROW"), true)
        @Expect(probeUnit { => canonicalize(f).toString() }.contains("THROW"), true)
        @Expect(removeIfExists(f), false)
        h.close()
        @Expect(exists(f), false)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func deletePendingNameReusableInWindow(): Unit {
        let dir = "./hlt_delpend_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/pending.txt"
        File.writeTo(f, [48, 49, 50])
        File.writeTo("${dir}/other.txt", [79, 79])
        let h = File(f, OpenMode.ReadWrite)
        @Expect(probeUnit { => remove(f) }.contains("NO-THROW"), true)
        @Expect(probeUnit { => File.create(f).close() }.contains("NO-THROW"), true)
        @Expect(probeUnit { => rename("${dir}/other.txt", to: f, overwrite: true) }.contains("NO-THROW"), true)
        h.close()
        @Expect(exists(f), true)
        @Expect(FileInfo(f).size, 2)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func deletePendingOrphanWriteVanishesAtClose(): Unit {
        let dir = "./hlt_delpend_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/pending.txt"
        File.writeTo(f, [48, 49, 50])
        let h = File(f, OpenMode.ReadWrite)
        @Expect(probeUnit { => remove(f) }.contains("NO-THROW"), true)
        @Expect(probeUnit { => h.write([1, 2, 3]) }.contains("NO-THROW"), true)
        h.seek(SeekPosition.Begin(0))
        let b = Array<Byte>(3, repeat: 0)
        @Expect(h.read(b), 3)
        @Expect(b[0] == 1 && b[1] == 2 && b[2] == 3, true)
        h.close()
        @Expect(exists(f), false)
        @Expect(Directory.readFrom(dir).size, 0)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func deletePendingTwoHandlesAndRecursiveDir(): Unit {
        let dir = "./hlt_delpend_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/two.txt"
        File.writeTo(f, [48, 49, 50])
        let h1 = File(f, OpenMode.ReadWrite)
        let h2 = File(f, OpenMode.Read)
        @Expect(probeUnit { => remove(f) }.contains("NO-THROW"), true)
        h1.close()
        h2.close()
        @Expect(exists(f), false)
        let dd = "${dir}/deep"
        Directory.create(dd, recursive: true)
        let ch = "${dd}/child.txt"
        File.writeTo(ch, [1, 2, 3])
        File.writeTo("${dd}/sib.txt", [4])
        let hd = File(ch, OpenMode.Read)
        @Expect(probeUnit { => remove(ch) }.contains("NO-THROW"), true)
        @Expect(probeUnit { => remove(dd, recursive: true) }.contains("NO-THROW"), true)
        @Expect(exists(dd), false)
        hd.close()
        @Expect(exists(dd), false)
        @Expect(exists(ch), false)
        let _ = removeIfExists(dir, recursive: true)
    }
}
