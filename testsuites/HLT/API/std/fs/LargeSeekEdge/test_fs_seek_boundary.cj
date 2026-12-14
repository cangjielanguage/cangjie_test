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

func probeVal<T>(body: () -> T): String where T <: ToString {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

@Test
class TestFsSeekBoundary {
    @TestCase
    func negativeSeekRefused(): Unit {
        let dir = "./hlt_seekb_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/t.txt"
        File.writeTo(f, [48, 49, 50])
        let h = File(f, OpenMode.ReadWrite)
        let r = probeUnit { => h.seek(SeekPosition.Begin(-1)) }
        @Expect(r.contains("THROW"), true)
        h.close()
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func moderateBeyondEofSeekReadZeroWriteExtends(): Unit {
        let dir = "./hlt_seekb_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/t.txt"
        File.writeTo(f, [48, 49, 50])
        let h = File(f, OpenMode.ReadWrite)
        @Expect(probeUnit { => h.seek(SeekPosition.Begin(100)) }.contains("NO-THROW"), true)
        let b = Array<Byte>(1, repeat: 0)
        @Expect(h.read(b), 0)
        @Expect(probeUnit { => h.write([88]) }.contains("NO-THROW"), true)
        @Expect(FileInfo(f).size, 101)
        h.seek(SeekPosition.Begin(100))
        let b2 = Array<Byte>(1, repeat: 0)
        @Expect(h.read(b2), 1)
        @Expect(b2[0], 88)
        h.close()
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func seekInt64MaxHandledAndRecoverable(): Unit {
        let dir = "./hlt_seekb_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/t.txt"
        File.writeTo(f, [48, 49, 50])
        let h = File(f, OpenMode.ReadWrite)
        let sr = probeUnit { => h.seek(SeekPosition.Begin(9223372036854775807)) }
        if (sr.contains("NO-THROW")) {
            let bigR = probeVal { => let b = Array<Byte>(1, repeat: 0); h.read(b) }
            @Expect(bigR.contains("THROW") || bigR.contains("OK 0"), true)
        }
        @Expect(probeUnit { => h.seek(SeekPosition.Begin(0)) }.contains("NO-THROW"), true)
        let b = Array<Byte>(3, repeat: 0)
        @Expect(h.read(b), 3)
        @Expect(b[0] == 48 && b[1] == 49 && b[2] == 50, true)
        h.close()
        let _ = removeIfExists(dir, recursive: true)
    }
}
