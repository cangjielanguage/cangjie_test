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

func toBytes(s: String): Array<Byte> {
    let arr = ArrayList<UInt8>()
    for (ch in s) {
        arr.add(ch)
    }
    return arr.toArray()
}

func mkJunction(link: String, target: String): String {
    let r = executeWithOutput("cmd", ["/c", "mklink", "/J", link, target],
        workingDirectory: None<Path>, environment: None<Map<String, String>>,
        stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
    let (code, _, _) = r
    return "${code}"
}

@Test
class TestFsAliasSamefile {
    @TestCase
    func rename83AliasOverwriteKeepsFile(): Unit {
        let dir = "./hlt_alias83_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let long = "${dir}/abcdefghij.txt"
        File.writeTo(long, [76, 79])
        let q = executeWithOutput("powershell", ["-NoProfile", "-Command",
            "(New-Object -ComObject Scripting.FileSystemObject).GetFile('" + canonicalize(long).toString() + "').ShortName"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        let shortName = String.fromUtf8(q[1]).trimAscii()
        let short = "${dir}/${shortName}"
        let r = probeUnit { => rename(long, to: short, overwrite: true) }
        let alive = exists(long) || exists(short)
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("NO-THROW"), true)
        @Expect(alive, true)
    }

    @TestCase
    func renameJunctionAliasOverwriteKeepsFile(): Unit {
        let dir = "./hlt_aliasj_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/jd", recursive: true)
        let rf = "${dir}/jd/real.txt"
        File.writeTo(rf, [82, 70])
        let absD = canonicalize("${dir}/jd").toString()
        @Expect(mkJunction("${canonicalize(dir).toString()}\\j", absD), "0")
        let jf = "${dir}/j/real.txt"
        let r = probeUnit { => rename(rf, to: jf, overwrite: true) }
        let alive = exists(rf) || exists(jf)
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("NO-THROW"), true)
        @Expect(alive, true)
    }
}
