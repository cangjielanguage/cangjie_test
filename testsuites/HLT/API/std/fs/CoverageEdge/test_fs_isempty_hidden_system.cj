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
import std.process.*
import std.collection.*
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

func attrib(path: String, flags: String): Int64 {
    let r = executeWithOutput("cmd", ["/c", "attrib", flags, path],
        workingDirectory: None<Path>, environment: None<Map<String, String>>,
        stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
    return r[0]
}

@Test
class TestFsIsEmpty {
    @TestCase
    func isEmptyHiddenSystemFileDoesNotThrow(): Unit {
        let dir = "./hlt_isempty_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        File.writeTo("${dir}/normal.txt", [78])
        File.writeTo("${dir}/hs.txt", [72, 83])
        let absD = canonicalize(dir).toString()
        @Expect(attrib("${absD}\\hs.txt", "+h +s"), 0)
        @Expect(attrib("${absD}\\hs.txt", "-a"), 0)
        let r = probeUnit { => Directory.isEmpty(dir) }
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("NO-THROW"), true)
        @Expect(r.contains("true"), true)
    }
}
