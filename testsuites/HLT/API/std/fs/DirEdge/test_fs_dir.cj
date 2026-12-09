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

func newDirScratch(name: String): String {
    let dir = "./hlt_dir_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

func buildLeakTree(base: String, tag: String): String {
    let d = "${base}/${tag}"
    Directory.create("${d}/sub", recursive: true)
    File.writeTo("${d}/sub/inner.txt", [1, 2, 3])
    File.writeTo("${d}/f0.txt", [4, 5, 6])
    return d
}

func gcNoise(): Unit {
    var acc: Int64 = 0
    var i: Int64 = 0
    while (i < 30) {
        let junk = Array<Byte>(65536, { j: Int64 => 1 })
        acc += Int64(junk[0])
        i += 1
    }
    if (acc < 0) { println("") }
}

func readFromWithRetry(d: String): Array<FileInfo> {
    var t: Int64 = 0
    while (t <= 5) {
        var gotOpt: Option<Array<FileInfo>> = None
        try { gotOpt = Some(Directory.readFrom(d)) } catch (e: Exception) { }
        if (let Some(g) <- gotOpt) { return g }
        gcNoise()
        t += 1
    }
    return Directory.readFrom(d)
}

@Test
class TestFsDirHealth {
    @TestCase
    func readFromDoesNotBlockChildOps(): Unit {
        let base = newDirScratch("childops")
        let d = buildLeakTree(base, "t")
        var i: Int64 = 0
        while (i < 82) {
            let _ = Directory.readFrom(d)
            i += 1
        }
        let rSubIn = probeUnit { => rename("${d}/sub", to: "${d}/sub2") }
        let rFile = probeUnit { => rename("${d}/f0.txt", to: "${d}/f1.txt") }
        let rSubOut = probeUnit { => rename("${d}/sub2", to: "${base}/sub2-out") }
        let rRead = probeUnit { => let _ = readFromWithRetry(d) }
        let _ = probeUnit { => removeIfExists(base, recursive: true) }
        @Expect(rSubIn, "NO-THROW")
        @Expect(rFile, "NO-THROW")
        @Expect(rSubOut, "NO-THROW")
        @Expect(rRead, "NO-THROW")
    }

}
