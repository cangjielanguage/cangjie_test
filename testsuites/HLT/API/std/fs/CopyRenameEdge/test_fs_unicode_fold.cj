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
class TestFsUnicodeFold {
    @TestCase
    func renameUnicodeFoldOverwriteKeepsFile(): Unit {
        let dir = "./hlt_ufold_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let lo = "e\u{00e9}.txt"
        let up = "E\u{00c9}.TXT"
        File.writeTo("${dir}/${lo}", [76, 79])
        let r = probeUnit { => rename("${dir}/${lo}", to: "${dir}/${up}", overwrite: true) }
        let alive = exists("${dir}/${lo}") || exists("${dir}/${up}")
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("NO-THROW"), true)
        @Expect(alive, true)
    }

    @TestCase
    func dotlessIPairIndependentFiles(): Unit {
        let dir = "./hlt_ufold_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let lo = "\u{0131}x.txt"
        let up = "IX.txt"
        File.writeTo("${dir}/${lo}", [76, 79])
        @Expect(probeUnit { => File.create("${dir}/${up}").close() }.contains("NO-THROW"), true)
        @Expect(probeUnit { => rename("${dir}/${lo}", to: "${dir}/${up}", overwrite: true) }.contains("NO-THROW"), true)
        @Expect(exists("${dir}/${lo}"), false)
        @Expect(exists("${dir}/${up}"), true)
        @Expect(FileInfo("${dir}/${up}").size, 2)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func unicodeFoldOverwriteFalseRefused(): Unit {
        let dir = "./hlt_ufold_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let lo = "e\u{00e9}r.txt"
        let up = "E\u{00c9}R.TXT"
        File.writeTo("${dir}/${lo}", [76, 79])
        let r = probeUnit { => rename("${dir}/${lo}", to: "${dir}/${up}", overwrite: false) }
        @Expect(r.contains("THROW"), true)
        @Expect(exists("${dir}/${lo}"), true)
        @Expect(probeUnit { => copy("${dir}/${lo}", to: "${dir}/${up}", overwrite: false) }.contains("THROW"), true)
        @Expect(exists("${dir}/${lo}"), true)
        let _ = removeIfExists(dir, recursive: true)
    }
}
