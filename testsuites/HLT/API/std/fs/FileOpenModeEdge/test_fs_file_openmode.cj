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

func newScratch(name: String): String {
    let dir = "./hlt_fm_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@When[os == "Windows"]
@Test
class TestFsFileOpenMode {
    @TestCase
    func writeModeTruncates(): Unit {
        let dir = newScratch("trunc")
        let f = "${dir}/a.txt"
        File.writeTo(f, [65, 66, 67])
        let w = File(f, OpenMode.Write)
        w.write([88, 89, 90])
        w.close()
        let back = File.readFrom(f)
        let want: Array<Byte> = [88, 89, 90]
        let _ = remove(dir, recursive: true)
        @Expect(back == want, true)
    }

    @TestCase
    func readWriteModeNoTruncate(): Unit {
        let dir = newScratch("rw")
        let f = "${dir}/a.txt"
        File.writeTo(f, [88, 89, 90])
        let rw = File(f, OpenMode.ReadWrite)
        rw.seek(SeekPosition.Begin(1))
        rw.write([65])
        rw.close()
        let back = File.readFrom(f)
        let want: Array<Byte> = [88, 65, 90]
        let _ = remove(dir, recursive: true)
        @Expect(back == want, true)
    }

    @TestCase
    func readModeMissingThrows(): Unit {
        let dir = newScratch("miss")
        let r = probeUnit { => let f = File("${dir}/missing.txt", OpenMode.Read); f.close() }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func createExistingThrows(): Unit {
        let dir = newScratch("cex")
        let f = "${dir}/a.txt"
        File.writeTo(f, [65, 66])
        let r = probeUnit { => let g = File.create(f); g.close() }
        let intact = File.readFrom(f) == [65, 66]
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(intact, true)
    }

    @TestCase
    func appendToAppends(): Unit {
        let dir = newScratch("app")
        let f = "${dir}/a.txt"
        File.writeTo(f, [65, 66, 67])
        File.appendTo(f, [68])
        let back = File.readFrom(f)
        let want: Array<Byte> = [65, 66, 67, 68]
        let _ = remove(dir, recursive: true)
        @Expect(back == want, true)
    }

    @TestCase
    func seekBeginEndAndLength(): Unit {
        let dir = newScratch("seek")
        let f = "${dir}/a.txt"
        File.writeTo(f, [88, 89, 90])
        let s = File(f, OpenMode.Read)
        let buf: Array<Byte> = [0]
        s.seek(SeekPosition.Begin(2))
        let n = s.read(buf)
        let b1 = buf[0]
        s.seek(SeekPosition.End(-1))
        s.read(buf)
        let b2 = buf[0]
        let len = s.length
        s.close()
        let closed = s.isClosed()
        let _ = remove(dir, recursive: true)
        @Expect(n, 1)
        @Expect(b1, 90)
        @Expect(b2, 90)
        @Expect(len, 3)
        @Expect(closed, true)
    }

    @TestCase
    func writeAfterCloseThrows(): Unit {
        let dir = newScratch("closed")
        let f = "${dir}/a.txt"
        let cf = File.create(f)
        cf.close()
        let r = probeUnit { => cf.write([1]) }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func writeToOnDirectoryThrows(): Unit {
        let dir = newScratch("ondir")
        let sub = "${dir}/sub"
        Directory.create(sub)
        let r1 = probeUnit { => File.writeTo(sub, [1]) }
        let r2 = probeUnit { => let g = File(sub, OpenMode.Read); g.close() }
        let _ = remove(dir, recursive: true)
        @Expect(r1.contains("FSException"), true)
        @Expect(r2.contains("FSException"), true)
    }
}
