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

@Test
class TestFsCreateTemp {
    @TestCase
    func directoryCreateTempUnique(): Unit {
        let base = "./hlt_tmp_scratch_d"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        let before = Directory.readFrom(base).size
        let _ = Directory.createTemp(Path(base))
        let _ = Directory.createTemp(Path(base))
        var dirNames = ArrayList<String>()
        var newDirCount = 0
        for (e in Directory.readFrom(base)) {
            if (e.isDirectory()) {
                dirNames.add(e.name)
                newDirCount += 1
            }
        }
        let grew = newDirCount == before + 2
        var distinct = false
        if (dirNames.size >= 2) {
            distinct = dirNames[0] != dirNames[1]
        }
        let _ = remove(base, recursive: true)
        @Expect(grew, true)
        @Expect(distinct, true)
    }

    @TestCase
    func fileCreateTempUniqueAndWritable(): Unit {
        let base = "./hlt_tmp_scratch_f"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        let r1 = probeUnit { => let f = File.createTemp(Path(base)); f.write([1]); f.close() }
        let r2 = probeUnit { => let f = File.createTemp(Path(base)); f.close() }
        var names = ArrayList<String>()
        for (e in Directory.readFrom(base)) {
            if (e.isRegular()) { names.add(e.name) }
        }
        let distinct = names.size == 2 && names[0] != names[1]
        let _ = remove(base, recursive: true)
        @Expect(r1, "NO-THROW")
        @Expect(r2, "NO-THROW")
        @Expect(distinct, true)
    }

    @TestCase
    func createTempMissingBaseThrows(): Unit {
        let r1 = probeUnit { => let _ = Directory.createTemp(Path("./hlt_no_base_xyz")) }
        let r2 = probeUnit { => let f = File.createTemp(Path("./hlt_no_base_xyz")); f.close() }
        @Expect(r1.contains("FSException"), true)
        @Expect(r2.contains("FSException"), true)
    }

    @TestCase
    func createTempConcurrentUniqueness(): Unit {
        let base = "./hlt_tmp_scratch_c"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        let futures = ArrayList<Future<Int64>>()
        for (t in 0..8) {
            futures.add(spawn {
                var ok = 0
                for (i in 0..25) {
                    let f = File.createTemp(Path(base))
                    f.close()
                    ok += 1
                }
                ok
            })
        }
        var made = 0
        for (fu in futures) { made += fu.get() }
        var names = HashSet<String>()
        for (e in Directory.readFrom(base)) { names.add(e.name) }
        let _ = remove(base, recursive: true)
        @Expect(made, 200)
        @Expect(names.size, 200)
    }

    // Pin (issues/32): File.createTemp generates names per-thread as
    // tmpFile + <fixed base> + <letter a..z> - only 26 slots per thread on
    // Windows, so the 27th sequential call in one thread currently throws
    // FSException instead of rolling a new base. Until the generator is
    // unbounded/random (aligned with Directory.createTemp, which is genuinely
    // random), pin the documented floor: a full 26-slot window must succeed
    // before any failure (platforms with an unbounded generator make all 30).
    @TestCase
    func createTempSequentialWindowDoesNotExhaust(): Unit {
        let base = "./hlt_tmp_scratch_seq"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        var made = 0
        var firstFail = -1
        for (i in 0..30) {
            let r = probeUnit { =>
                let f = File.createTemp(Path(base))
                f.close()
            }
            if (r == "NO-THROW") { made += 1 } else if (firstFail == -1) { firstFail = i }
        }
        let _ = remove(base, recursive: true)
        @Expect(made >= 26)
        @Expect(firstFail == -1 || firstFail >= 26)
    }
}
