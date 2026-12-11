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
import std.collection.*
import std.sync.*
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
class TestFsSameObjectRace {
    @TestCase
    func sameObjectReadWriteInterleaveHealthy(): Unit {
        let dir = "./hlt_sorace_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/shared.bin"
        let big = Array<Byte>(262144, repeat: 7)
        File.writeTo(f, big)
        let h = File(f, OpenMode.ReadWrite)
        let futures = ArrayList<Future<String>>()
        futures.add(spawn {
            var ex: String = "NO-THROW"
            try {
                let buf = Array<Byte>(4096, repeat: 0)
                for (_ in 0..300) {
                    h.seek(SeekPosition.Begin(0))
                    let _ = h.read(buf)
                }
            } catch (e: Exception) {
                ex = "T1 ${e.toString()}"
            }
            ex
        })
        futures.add(spawn {
            var ex: String = "NO-THROW"
            try {
                let pat: Array<Byte> = [87, 82]
                for (i in 0..300) {
                    h.seek(SeekPosition.Begin((i * 1024) % (262144 - 2)))
                    h.write(pat)
                }
            } catch (e: Exception) {
                ex = "T2 ${e.toString()}"
            }
            ex
        })
        var clean = true
        for (fu in futures) {
            if (!fu.get().contains("NO-THROW")) { clean = false }
        }
        @Expect(clean, true)
        let chk = probeUnit {
            let b = Array<Byte>(16, repeat: 0)
            h.seek(SeekPosition.Begin(0))
            let _ = h.read(b)
        }
        @Expect(chk.contains("NO-THROW"), true)
        @Expect(FileInfo(f).size >= 262144, true)
        h.close()
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func sameObjectDoubleReaderHealthy(): Unit {
        let dir = "./hlt_sorace_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/shared.bin"
        File.writeTo(f, Array<Byte>(65536, repeat: 9))
        let h = File(f, OpenMode.Read)
        let futures = ArrayList<Future<String>>()
        futures.add(spawn {
            var ex: String = "NO-THROW"
            try {
                let buf = Array<Byte>(8192, repeat: 0)
                for (_ in 0..100) {
                    h.seek(SeekPosition.Begin(0))
                    let _ = h.read(buf)
                }
            } catch (e: Exception) {
                ex = "T3 ${e.toString()}"
            }
            ex
        })
        futures.add(spawn {
            var ex: String = "NO-THROW"
            try {
                let buf = Array<Byte>(8192, repeat: 0)
                for (_ in 0..100) {
                    h.seek(SeekPosition.Begin(4096))
                    let _ = h.read(buf)
                }
            } catch (e: Exception) {
                ex = "T4 ${e.toString()}"
            }
            ex
        })
        var clean = true
        for (fu in futures) {
            if (!fu.get().contains("NO-THROW")) { clean = false }
        }
        @Expect(clean, true)
        h.close()
        let _ = removeIfExists(dir, recursive: true)
    }
}
