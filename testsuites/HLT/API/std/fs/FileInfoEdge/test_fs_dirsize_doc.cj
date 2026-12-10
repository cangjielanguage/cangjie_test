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

@Test
class TestFsDirSizeDoc {
    @TestCase
    func dirSizeExcludesSubdirContent(): Unit {
        let dir = "./hlt_dsdoc_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let payload: Array<Byte> = Array<Byte>(1000, repeat: 88)
        File.writeTo("${dir}/f.txt", payload)
        @Expect(FileInfo(dir).size, 1000)
        Directory.create("${dir}/sub", recursive: true)
        let subPayload: Array<Byte> = Array<Byte>(500, repeat: 89)
        File.writeTo("${dir}/sub/s.bin", subPayload)
        @Expect(FileInfo(dir).size, 1000)
        @Expect(FileInfo("${dir}/sub").size, 500)
        remove("${dir}/sub/s.bin")
        @Expect(FileInfo(dir).size, 1000)
        let _ = removeIfExists(dir, recursive: true)
    }
}
