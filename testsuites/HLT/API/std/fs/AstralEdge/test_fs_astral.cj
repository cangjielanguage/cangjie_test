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

class WalkCounter {
    var n = 0
}

@Test
class TestFsAstral {
    @TestCase
    func astralFilenameRoundTripIdentity(): Unit {
        let dir = "./hlt_astral_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let leaf = "h𝄞𠀀✅.txt"
        let f = "${dir}/${leaf}"
        let content: Array<Byte> = "仓颉𝄞abc".toArray()
        @Expect(probeUnit { => File.writeTo(f, content) }.contains("NO-THROW"), true)
        @Expect(exists(f), true)
        var ident = false
        for (e in Directory.readFrom(dir)) {
            if (e.name == leaf) {
                ident = true
            }
        }
        @Expect(ident, true)
        @Expect(FileInfo(f).size, content.size)
        @Expect(canonicalize(f).toString().contains(leaf), true)
        @Expect(File.readFrom(f) == content, true)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func astralDirWalkRenameCopyRemove(): Unit {
        let dir = "./hlt_astral_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let dd = "${dir}/d𝄞𠀀"
        Directory.create(dd, recursive: true)
        let leaf = "h𝄞𠀀✅.txt"
        File.writeTo("${dd}/${leaf}", [1, 2, 3])
        let cnt = WalkCounter()
        @Expect(probeUnit { => Directory.walk(dd, { _: FileInfo => cnt.n += 1; return true }) }.contains("NO-THROW"), true)
        @Expect(cnt.n, 1)
        let leaf2 = "h2𝄞.txt"
        @Expect(probeUnit { => rename("${dd}/${leaf}", to: "${dd}/${leaf2}") }.contains("NO-THROW"), true)
        @Expect(exists("${dd}/${leaf}"), false)
        @Expect(exists("${dd}/${leaf2}"), true)
        @Expect(probeUnit { => copy("${dd}/${leaf2}", to: "${dd}/${leaf}", overwrite: true) }.contains("NO-THROW"), true)
        @Expect(exists("${dd}/${leaf}"), true)
        @Expect(probeUnit { => remove("${dd}/${leaf}") }.contains("NO-THROW"), true)
        @Expect(exists("${dd}/${leaf}"), false)
        let _ = removeIfExists(dir, recursive: true)
    }
}
