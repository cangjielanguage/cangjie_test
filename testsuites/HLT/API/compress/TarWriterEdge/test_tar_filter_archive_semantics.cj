/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: fjs_fail.tar.gz
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func makeStaging(dir: String): Unit {
    try { removeIfExists(Path(dir), recursive: true) } catch (e: Exception) { }
    Directory.create(Path(dir))
    Directory.create(Path(dir + "/sub"))
    File.writeTo(Path(dir + "/f1.txt"), "one".toArray())
    File.writeTo(Path(dir + "/sub/f2.txt"), "two".toArray())
}

@Test
class TestTarFilterArchiveSemantics {
    @TestCase
    func filterAllFalseYieldsExtractableEmptyArchive(): Unit {
        makeStaging("fjs1")
        TarGzip.archive(fromDir: Path("fjs1"), filter: {_: Path => false},
            destFile: Path("fjs_empty.tar.gz"), includeBaseDirectory: true)
        let sz = FileInfo("fjs_empty.tar.gz").size
        @Assert(sz > 0)
        Directory.create(Path("fjs1_dest"))
        TarGzip.extract(fromTarGzip: "fjs_empty.tar.gz", destDir: "fjs1_dest", overwrite: false)
        @Assert(!exists(Path("fjs1_dest/f1.txt")))
        @Assert(!exists(Path("fjs1_dest/sub/f2.txt")))
    }

    @TestCase
    func filterFailureLeavesNoDestFile(): Unit {
        makeStaging("fjs2")
        var escapedAsOther = false
        try {
            TarGzip.archive(fromDir: Path("fjs2"), filter: {_: Path => throw Exception("boom-filter")},
                destFile: Path("fjs_fail.tar.gz"), includeBaseDirectory: true)
        } catch (e: TarException) {
        } catch (e: Exception) {
            escapedAsOther = true
        }
        @Assert(exists(Path("fjs_fail.tar.gz")), false)
    }
}
