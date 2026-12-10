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
class TestFsCanonLoop {
    @TestCase
    func canonJunctionLoopCleanErrorMapping(): Unit {
        let base = "./hlt_canonloop_scratch"
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\hlt_canonloop_scratch"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        Directory.create(base, recursive: true)
        let absBase = canonicalize(base).toString()
        @Expect(mkJunction("${absBase}\\a", "${absBase}\\b"), "0")
        @Expect(mkJunction("${absBase}\\b", "${absBase}\\a"), "0")
        @Expect(exists("${base}/a"), true)
        let r = probeVal { canonicalize("${base}/a").toString() }
        @Expect(r.contains("THROW"), true)
        @Expect(r.contains("1921"), true)
        @Expect(r.contains("cannot be resolved"), true)
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\hlt_canonloop_scratch"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
    }

    @TestCase
    func canonJunctionCopyTargetKeepsDriveLetter(): Unit {
        let base = "./hlt_canonloop_scratch"
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\hlt_canonloop_scratch"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        Directory.create("${base}/realdir", recursive: true)
        let absBase = canonicalize(base).toString()
        @Expect(mkJunction("${absBase}\\a", "${absBase}\\realdir"), "0")
        let r = probeUnit { => copy("${base}/a", to: "${base}/realdir/out", overwrite: true) }
        let _ = removeIfExists("${base}/realdir/out", recursive: true)
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\hlt_canonloop_scratch"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        let mangled = r.contains("symbolic link") && !r.contains("to 'C:")
        @Expect(mangled, false)
    }

    @TestCase
    func removeLoopParentJunctionLoopSucceeds(): Unit {
        let base = "./hlt_canonloop_scratch"
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\hlt_canonloop_scratch"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        Directory.create("${base}/realdir", recursive: true)
        File.writeTo("${base}/realdir/g.txt", [1])
        File.writeTo("${base}/sib.txt", [2])
        let absBase = canonicalize(base).toString()
        @Expect(mkJunction("${absBase}\\a", "${absBase}\\b"), "0")
        @Expect(mkJunction("${absBase}\\b", "${absBase}\\a"), "0")
        let r = probeUnit { => removeIfExists(base, recursive: true) }
        @Expect(r.contains("NO-THROW"), true)
        @Expect(exists(base), false)
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\hlt_canonloop_scratch"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
    }

    @TestCase
    func canonJunctionExpandsToTargetPath(): Unit {
        let base = "./hlt_canonloop_scratch"
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\hlt_canonloop_scratch"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        Directory.create("${base}/realdir", recursive: true)
        File.writeTo("${base}/realdir/f.txt", [1])
        let absBase = canonicalize(base).toString()
        @Expect(mkJunction("${absBase}\\a", "${absBase}\\realdir"), "0")
        @Expect(exists("${base}/a/f.txt"), true)
        let canon = canonicalize("${base}/a/f.txt").toString()
        @Expect(canon.contains("realdir"), true)
        @Expect(canon.contains("\\a\\"), false)
        let _ = removeIfExists("${base}/realdir/f.txt", recursive: true)
        let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\hlt_canonloop_scratch"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
    }
}
