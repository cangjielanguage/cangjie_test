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

func probeVal<T>(body: () -> T): String where T <: ToString {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

@Test
class TestFsDirSize {
    @TestCase
    func dirSizeRecursiveInt64NoTruncation(): Unit {
        let dir = "./hlt_ds64_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/sub", recursive: true)
        for (n in ["a.bin", "b.bin"]) {
            let w = File("${dir}/sub/${n}", OpenMode.ReadWrite)
            w.seek(SeekPosition.Begin(2147483648))
            w.write([65])
            w.close()
        }
        let sz = probeVal { FileInfo(dir).size }
        let szSub = probeVal { FileInfo("${dir}/sub").size }
        let _ = removeIfExists(dir, recursive: true)
        @Expect(sz.contains("4294967298"), true)
        @Expect(szSub.contains("4294967298"), true)
    }
}
