/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// (host_win)EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (host_win)RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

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
class TestFsStubSemantics {
    @TestCase
    func canReadStubTrueOnReadonlyFile(): Unit {
        let dir = "./hlt_stub_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/f.txt"
        File.writeTo(f, [65, 66])
        let fi = FileInfo(f)
        let _ = fi.setWritable(false)
        @Expect(fi.canRead(), true)
        @Expect(fi.canWrite(), false)
        let _ = fi.setWritable(true)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func setReadableStubNoEffect(): Unit {
        let dir = "./hlt_stub_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/f.txt"
        File.writeTo(f, [65, 66])
        let fi = FileInfo(f)
        let sr = fi.setReadable(false)
        @Expect(sr, false)
        @Expect(fi.canRead(), true)
        @Expect(probeUnit { => File(f, OpenMode.Read).close() }.contains("NO-THROW"), true)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func setExecutableStubNoOp(): Unit {
        let dir = "./hlt_stub_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/f.txt"
        File.writeTo(f, [65, 66])
        let fi = FileInfo(f)
        let se = fi.setExecutable(false)
        @Expect(se, false)
        @Expect(fi.canExecute(), false)
        let _ = removeIfExists(dir, recursive: true)
    }
}
