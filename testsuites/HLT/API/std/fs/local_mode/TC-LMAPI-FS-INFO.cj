/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.fs.*
import std.io.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

func prepareFixture(): Unit {
    let payload: Array<Byte> = [72, 69, 76, 76, 79]
    File.writeTo("./lm_fs_probe.txt", payload)
}

@Test
class Test_TC_LMAPI_FS_INFO {
    // FS-011/012: exists over a local Path and a local String
    @TestCase
    func existsOverloads(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        @Expect(exists(Path(raw) @local!), true)
        @Expect(exists(raw), true)
    }

    // FS-001/002: canonicalize from a String and from a Path
    @TestCase
    func canonicalizeOverloads(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let c1: Path @local! = canonicalize(raw)
        @Expect(c1.isAbsolute(), true)
        @Expect(String(c1.fileName) == "lm_fs_probe.txt")
        let c2: Path @local! = canonicalize(Path(raw) @local!)
        @Expect(String(c2.fileName) == "lm_fs_probe.txt")
    }

    // FS-022/023/024/026: FileInfo from Path and from String, size and name
    @TestCase
    func fileInfoSizeAndName(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let info: FileInfo @local! = FileInfo(Path(raw) @local!) @local!
        let info2: FileInfo @local! = FileInfo(raw) @local!
        @Expect(info.size, 5)
        @Expect(info2.size, 5)
        @Expect(String(info.name) == "lm_fs_probe.txt")
    }

    // FS-025: absolute path, asserted by suffix only (no machine-specific text)
    @TestCase
    func absolutePathSuffix(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let info: FileInfo @local! = FileInfo(raw) @local!
        let p: Path @local? = info.path
        @Expect(p.toString().endsWith("lm_fs_probe.txt"), true)
    }

    // constraint: FileInfo on a missing path raises FSException
    @TestCase
    func missingFileInfoConstraint(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        removeIfExists("./lm_fs_probe.txt")
        @Expect(exists(raw), false)
        var e = @ExpectThrows[FSException](FileInfo(raw))
        @Expect(e?.message, Some("The input path `./lm_fs_probe.txt` does not exist."))
    }
}
