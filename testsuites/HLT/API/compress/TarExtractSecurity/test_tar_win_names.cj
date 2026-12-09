/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: win_names.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func extractTo(dest: String, overwrite: Bool): String {
    try { removeIfExists(Path(dest), recursive: true) } catch (e: Exception) { }
    Directory.create(Path(dest))
    try {
        Tar.extract(fromTar: "win_names.tar", destDir: dest, overwrite: overwrite)
        return "OK"
    } catch (e: TarException) {
        return "TAREX: " + e.message
    } catch (e: Exception) {
        return "OTHER: " + e.message
    }
}

func fileHead(path: String): String {
    let data = File.readFrom(Path(path))
    var s = ""
    var i: Int64 = 0
    while (i < data.size && i < 20) { s = s + String.fromUtf8([data[i]]); i += 1 }
    return s
}

@When[os == "Windows"]
@Test
class TestTarWinNames {
    @TestCase
    func winTrailingDotSpaceStripped(): Unit {
        let r = extractTo("wn_dest_over_true", true)
        @Assert(r, "OK")
        @Assert(fileHead("wn_dest_over_true/a_dot.txt"), "CONTENT-ADOT")
        @Assert(fileHead("wn_dest_over_true/b_space.txt"), "CONTENT-BSPACE")
        @Assert(fileHead("wn_dest_over_true/c_dev"), "CONTENT-CDEV")
        @Assert(fileHead("wn_dest_over_true/nested/child_dot"), "CONTENT-CHILD")
    }

    @TestCase
    func winCaseCollisionBlockedWhenOverwriteFalse(): Unit {
        let r = extractTo("wn_dest_over_false", false)
        @Assert(r.startsWith("TAREX"))
        @Assert(r.contains("already exists"))
        @Assert(fileHead("wn_dest_over_false/case_a.txt"), "CONTENT-LOWER")
    }

    @TestCase
    func winCaseCollisionOverwriteTrueLastWins(): Unit {
        let r = extractTo("wn_dest_over_true2", true)
        @Assert(r, "OK")
        @Assert(fileHead("wn_dest_over_true2/CASE_A.TXT"), "CONTENT-UPPER")
    }
}
