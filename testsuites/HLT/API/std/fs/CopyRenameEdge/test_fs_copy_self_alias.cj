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

@Test
class TestFsCopySelfAlias {
    @TestCase
    func copySelfAliasBehaviorConsistent(): Unit {
        let dir = "./hlt_csa_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/srcdirwithlongname", recursive: true)
        File.writeTo("${dir}/srcdirwithlongname/content.txt", [67, 68])
        let exact = probeUnit { => copy("${dir}/srcdirwithlongname", to: "${dir}/srcdirwithlongname", overwrite: true) }
        @Expect(exact.contains("THROW"), true)
        let q = executeWithOutput("powershell", ["-NoProfile", "-Command",
            "(New-Object -ComObject Scripting.FileSystemObject).GetFolder('" + canonicalize("${dir}/srcdirwithlongname").toString() + "').ShortName"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        let shortName = String.fromUtf8(q[1]).trimAscii()
        let alias = "${dir}/${shortName}"
        let aliasCopy = probeUnit { => copy("${dir}/srcdirwithlongname", to: alias, overwrite: true) }
        let _ = removeIfExists(dir, recursive: true)
        @Expect(aliasCopy, exact)
    }
}
