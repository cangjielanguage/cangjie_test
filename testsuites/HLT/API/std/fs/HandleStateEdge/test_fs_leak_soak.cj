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

func mkTree(dir: String, files: Int64): Unit {
    Directory.create(dir, recursive: true)
    for (i in 0..files) {
        let payload: Array<Byte> = [70, UInt8(i % 251)]
        File.writeTo("${dir}/f${i}.txt", payload)
    }
}

@Test
class TestFsLeakSoak {
    @TestCase
    func readFromRemoveImmediateNoLeak(): Unit {
        let base = "./hlt_leaksoak_scratch"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        var failures = 0
        for (i in 0..20) {
            let dir = "${base}/l1_${i}"
            mkTree(dir, 2)
            let _ = Directory.readFrom(dir)
            let r = probeUnit { => remove(dir, recursive: true) }
            if (!r.contains("NO-THROW")) {
                failures += 1
            }
        }
        @Expect(failures, 0)
        let _ = removeIfExists(base, recursive: true)
    }

    @TestCase
    func walkEarlyStopRemoveNoLeak(): Unit {
        let base = "./hlt_leaksoak_scratch"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        var failures = 0
        for (i in 0..20) {
            let dir = "${base}/l2_${i}"
            mkTree(dir, 3)
            let _ = probeUnit {
                Directory.walk(dir, { _: FileInfo => return false })
            }
            let r = probeUnit { => remove(dir, recursive: true) }
            if (!r.contains("NO-THROW")) {
                failures += 1
            }
        }
        @Expect(failures, 0)
        let _ = removeIfExists(base, recursive: true)
    }
}
