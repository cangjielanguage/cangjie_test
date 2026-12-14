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

func probeVal<T>(body: () -> T): String where T <: ToString {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func mkJunction(link: String, target: String): String {
    let r = executeWithOutput("cmd", ["/c", "mklink", "/J", link, target],
        workingDirectory: None<Path>, environment: None<Map<String, String>>,
        stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
    let (code, _, _) = r
    return "${code}"
}

@Test
class TestFsJunctionDestRename {
    @TestCase
    func renameOntoJunctionDestKeepsJunction(): Unit {
        let dir = "./hlt_jdest_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/realdir", recursive: true)
        File.writeTo("${dir}/realdir/victim.txt", [86])
        let absD = canonicalize(dir).toString()
        @Expect(mkJunction("${absD}\\j", "${absD}\\realdir"), "0")
        let src = "${dir}/src.txt"
        File.writeTo(src, [83, 82, 67])
        let r = probeUnit { => rename(src, to: "${dir}/j", overwrite: true) }
        let jLinkAlive = probeVal { FileInfo("${dir}/j").isSymbolicLink() }.contains("OK true")
        let victimAlive = exists("${dir}/realdir/victim.txt")
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", absD],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("THROW"), true)
        @Expect(jLinkAlive, true)
        @Expect(victimAlive, true)
    }
}
