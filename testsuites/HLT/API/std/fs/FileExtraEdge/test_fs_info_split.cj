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
class TestFsInfoSplit {
    @TestCase
    func renameUnderHandleInfoChannelConsistent(): Unit {
        let dir = "./hlt_infosplit_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/f.txt"
        File.writeTo(f, [72, 73])
        let h = File(f, OpenMode.ReadWrite)
        let _ = rename(f, to: "${dir}/g.txt")
        let b = Array<Byte>(8, repeat: 0)
        let readOk = probeVal { h.seek(SeekPosition.Begin(0)); h.read(b) }.contains("OK")
        let lenOk = probeVal { h.length }.contains("OK")
        let infoOk = probeVal { h.info.size }.contains("OK")
        h.close()
        let _ = removeIfExists(dir, recursive: true)
        @Expect(readOk, true)
        @Expect(lenOk, true)
        @Expect(infoOk, true)
    }
}
