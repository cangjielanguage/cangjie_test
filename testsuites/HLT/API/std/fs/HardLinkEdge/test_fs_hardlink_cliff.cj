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
class TestFsHardlinkCliff {
    @TestCase
    func hardlinkCliff1024PreciseMapping(): Unit {
        let dir = "./hlt_hlcliff_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let base = "${dir}/base.txt"
        File.writeTo(base, [66])
        var made = 0
        var firstFailIdx = -1
        var failMsg = ""
        for (i in 0..1030) {
            let lk = "${dir}/l${i}.txt"
            let r = probeUnit { => HardLink.create(lk, to: base) }
            if (r.contains("NO-THROW")) {
                made += 1
            } else {
                if (firstFailIdx == -1) {
                    firstFailIdx = i
                    failMsg = r
                }
            }
        }
        @Expect(made, 1023)
        @Expect(firstFailIdx, 1023)
        @Expect(failMsg.contains("1142"), true)
        @Expect(failMsg.contains("more links"), true)
        @Expect(exists(base), true)
        @Expect(probeUnit { => let w = File(base, OpenMode.ReadWrite) }.contains("NO-THROW"), true)
        let _ = removeIfExists(dir, recursive: true)
    }
}
