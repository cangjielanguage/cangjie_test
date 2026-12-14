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
class TestFsMsgQuality2 {
    @TestCase
    func copyFailureMsgNoQuadrupleEchoNoPseudoCode(): Unit {
        let dir = "./hlt_msgq2_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [1])
        File.writeTo(dst, [2])
        let _ = FileInfo(dst).setWritable(false)
        let r = probeUnit { => copy(src, to: dst, overwrite: true) }
        let _ = FileInfo(dst).setWritable(true)
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("for paths"), false)
        @Expect(r.contains("native function returned"), false)
    }

    @TestCase
    func closedStateSeekMsgAttributionAccurate(): Unit {
        let dir = "./hlt_msgq2_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/closed.txt"
        File.writeTo(f, [1])
        let h = File(f, OpenMode.Read)
        h.close()
        let r = probeUnit { => h.seek(SeekPosition.Begin(0)) }
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("does not support seeking"), false)
    }

    @TestCase
    func closedStateLengthSentinelMinusOneLocked(): Unit {
        let dir = "./hlt_msgq2_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/closed.txt"
        File.writeTo(f, [1])
        let h = File(f, OpenMode.Read)
        h.close()
        let r = probeVal { => h.length }
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("OK -1"), true)
    }

    @TestCase
    func seekHugeOffsetReadNoPseudoByteCount(): Unit {
        let dir = "./hlt_msgq2_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/closed.txt"
        File.writeTo(f, [1])
        let h = File(f, OpenMode.ReadWrite)
        let _ = h.seek(SeekPosition.Begin(9223372036854775807))
        let r = probeUnit { => let b = Array<Byte>(1, repeat: 0); h.read(b) }
        h.close()
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("read -1 bytes"), false)
    }

    @TestCase
    func negativeSeekMsgCarriesWin32Text(): Unit {
        let dir = "./hlt_msgq2_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/closed.txt"
        File.writeTo(f, [1])
        let h = File(f, OpenMode.ReadWrite)
        let r = probeUnit { => h.seek(SeekPosition.Begin(-1)) }
        h.close()
        let _ = removeIfExists(dir, recursive: true)
        @Expect(r.contains("error code 131."), false)
    }
}
