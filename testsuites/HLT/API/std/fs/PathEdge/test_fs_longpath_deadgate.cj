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
import std.collection.*
import std.process.*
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

func cmdCleanup(): Unit {
    let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", ".\\build\\hlt_lpdead_scratch"],
        workingDirectory: None<Path>, environment: None<Map<String, String>>,
        stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
}

func toBytes(s: String): Array<Byte> {
    let arr = ArrayList<UInt8>()
    for (ch in s) {
        arr.add(ch)
    }
    return arr.toArray()
}

func buildPaths(leaf: String): (String, String, String) {
    var rel = ""
    for (i in 0..24) {
        rel += "deepdir0000${i}\\"
    }
    rel += leaf
    let cwdAbs = canonicalize(".").toString()
    let longPath = cwdAbs + "\\build\\hlt_lpdead_scratch\\" + rel
    let dev = "\\\\?\\" + longPath
    let parentDev = dev[0..dev.size - leaf.size - 1]
    return (longPath, dev, parentDev)
}

@Test
class TestFsLongPathDeadGate {
    @TestCase
    func longPathPlainSpellingAllChannelsFail(): Unit {
        let (longPath, dev, parentDev) = buildPaths("deep.txt")
        let cr = probeUnit { => Directory.create(parentDev, recursive: true) }
        @Expect(cr.contains("NO-THROW") || cr.contains("already exists"), true)
        @Expect(probeUnit { => File(dev, OpenMode.ReadWrite).close() }.contains("NO-THROW"), true)
        File.writeTo(dev, toBytes("LP"))
        @Expect(exists(dev), true)
        @Expect(exists(longPath), false)
        @Expect(probeUnit { => File(longPath, OpenMode.Read).close() }.contains("THROW"), true)
        @Expect(probeUnit { => FileInfo(longPath).size }.contains("THROW"), true)
        @Expect(probeUnit { => canonicalize(longPath).toString() }.contains("THROW"), true)
        @Expect(probeUnit { => remove(longPath) }.contains("THROW"), true)
        @Expect(probeUnit { => remove(dev) }.contains("NO-THROW"), true)
        @Expect(exists(longPath), false)
    }

    @TestCase
    func longPathExplicitDeviceSpellingWorks(): Unit {
        let (longPath, dev, parentDev) = buildPaths("deep2.txt")
        let cr = probeUnit { => Directory.create(parentDev, recursive: true) }
        @Expect(cr.contains("NO-THROW") || cr.contains("already exists"), true)
        File.writeTo(dev, toBytes("OKDATA"))
        @Expect(File.readFrom(dev) == toBytes("OKDATA"), true)
        @Expect(FileInfo(dev).size, 6)
        @Expect(probeUnit { => copy(dev, to: "./build/hlt_lpdead_copy.txt", overwrite: true) }.contains("NO-THROW"), true)
        @Expect(exists("./build/hlt_lpdead_copy.txt"), true)
        @Expect(probeUnit { => remove(dev) }.contains("NO-THROW"), true)
        let _ = removeIfExists("./build/hlt_lpdead_copy.txt")
    }

    @TestCase
    func deepDirPlainChannelsThrowCleanlyNoHang(): Unit {
        cmdCleanup()
        var rel = ""
        for (i in 0..24) {
            rel += "deepdir0000${i}\\"
        }
        let cwdAbs = canonicalize(".").toString()
        let deepDir = cwdAbs + "\\build\\hlt_lpdead_scratch\\" + rel
        let devDir = "\\\\?\\" + deepDir
        let cr = probeUnit { => Directory.create(devDir, recursive: true) }
        @Expect(cr.contains("NO-THROW") || cr.contains("already exists"), true)
        @Expect(exists(deepDir), false)
        @Expect(probeUnit { => let _ = FileInfo(deepDir).size }.contains("THROW"), true)
        @Expect(probeUnit { => let es = Directory.readFrom(deepDir) }.contains("THROW"), true)
        @Expect(probeUnit { => Directory.walk(deepDir, { _: FileInfo => return true }) }.contains("THROW"), true)
        @Expect(probeUnit { => remove(deepDir, recursive: true) }.contains("THROW"), true)
        cmdCleanup()
    }
}
