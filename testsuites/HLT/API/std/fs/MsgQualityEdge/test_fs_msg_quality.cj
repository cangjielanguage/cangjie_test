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
class TestFsMsgQuality {
    @TestCase
    func fileOpenMissingTypeAndCtx(): Unit {
        let dir = "./hlt_msg_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let r = probeUnit { => let f = File("${dir}/definitely_missing.txt", OpenMode.Read) }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(r.contains("definitely_missing.txt"), true)
    }

    @TestCase
    func fileOpenMissingParentNamesParent(): Unit {
        let r = probeUnit { => let f = File("./hlt_msg_no_parent_xyz/missing.txt", OpenMode.Read) }
        @Expect(r.contains("FSException"), true)
        @Expect(r.contains("hlt_msg_no_parent_xyz"), true)
    }

    @TestCase
    func removeMissingTypeAndCtx(): Unit {
        let r = probeUnit { => remove("./hlt_msg_scratch/gone_dir.txt") }
        @Expect(r.contains("FSException"), true)
        @Expect(r.contains("gone_dir.txt"), true)
    }

    @TestCase
    func copyDstExistsTypeAndCtx(): Unit {
        let dir = "./hlt_msg_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        File.writeTo("${dir}/src.txt", [1])
        File.writeTo("${dir}/dst.txt", [2])
        let r = probeUnit { => copy("${dir}/src.txt", to: "${dir}/dst.txt") }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(r.contains("dst.txt"), true)
    }

    @TestCase
    func errorMessagePathNoMixedSeparators(): Unit {
        let dir = "./hlt_msg_scratch2"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let r = probeUnit { => let f = File("${dir}/nope_mixed.txt", OpenMode.Read) }
        let _ = remove(dir, recursive: true)
        let hasBackslash = r.contains("\\")
        let hasForwardslash = r.contains("/")
        @Expect(hasBackslash && hasForwardslash, false)
    }
}
