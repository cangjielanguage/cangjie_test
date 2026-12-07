/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime License Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: cf_parent_is_file.tar, cf_dup_file.tar, cf_file_then_dir.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import std.fs.*
import std.io.*
import stdx.compress.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func extractKind(tar: String, dest: String, overwrite: Bool): String {
    var kind = "OK"
    try {
        Tar.extract(fromTar: tar, destDir: dest, overwrite: overwrite)
    } catch (e2: TarException) {
        kind = "TAREX"
    } catch (e2: Exception) {
        kind = "OTHER"
    }
    return kind
}

@Test
class TestTarConflictExtract {
    @TestCase
    func parentIsFileSubEntryTarException(): Unit {
        removeIfExists(Path("cx_pf"), recursive: true)
        let k = extractKind("cf_parent_is_file.tar", "cx_pf", false)
        println("parent-is-file false: kind=${k}")
        removeIfExists(Path("cx_pf"), recursive: true)
        @Assert(k, "TAREX")
    }

    @TestCase
    func parentIsFileSubEntryOverwriteTarException(): Unit {
        removeIfExists(Path("cx_pft"), recursive: true)
        let k = extractKind("cf_parent_is_file.tar", "cx_pft", true)
        println("parent-is-file true: kind=${k}")
        removeIfExists(Path("cx_pft"), recursive: true)
        @Assert(k, "TAREX")
    }

    @TestCase
    func duplicateEntryOverwriteFalseTarException(): Unit {
        removeIfExists(Path("cx_dup"), recursive: true)
        let k = extractKind("cf_dup_file.tar", "cx_dup", false)
        println("dup false: kind=${k}")
        removeIfExists(Path("cx_dup"), recursive: true)
        @Assert(k, "TAREX")
    }

    @TestCase
    func fileThenDirOverwriteFalseTarException(): Unit {
        removeIfExists(Path("cx_ftd"), recursive: true)
        let k = extractKind("cf_file_then_dir.tar", "cx_ftd", false)
        println("file-then-dir false: kind=${k}")
        removeIfExists(Path("cx_ftd"), recursive: true)
        @Assert(k, "TAREX")
    }
}
