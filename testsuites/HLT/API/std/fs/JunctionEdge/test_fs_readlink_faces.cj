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
class TestFsReadLinkFaces {
    @TestCase
    func readFromJunctionReturnsTargetWithoutDriveLetter(): Unit {
        let dir = "./hlt_rlf_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/realdir", recursive: true)
        let absD = canonicalize(dir).toString()
        @Expect(mkJunction("${absD}\\j", "${absD}\\realdir"), "0")
        let target = SymbolicLink.readFrom("${dir}/j").toString()
        @Expect(target.contains("realdir"), true)
        @Expect(target.startsWith("C:"), false)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func readFromRecursiveResolvesChainWithDriveLetter(): Unit {
        let dir = "./hlt_rlf_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/realdir", recursive: true)
        let absD = canonicalize(dir).toString()
        @Expect(mkJunction("${absD}\\j", "${absD}\\realdir"), "0")
        let resolved = SymbolicLink.readFrom("${dir}/j", recursive: true).toString()
        @Expect(resolved.contains("realdir"), true)
        @Expect(resolved.startsWith("C:"), true)
        let _ = removeIfExists(dir, recursive: true)
    }
}
