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

import std.collection.*
import std.collection.concurrent.*
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestChmEntryViewConcurrent {
    @TestCase
    func independentKeyEntryViewWritesAllPersist(): Unit {
        let chmA = ConcurrentHashMap<Int64, Int64>()
        let WRITERS = 8
        let PER = 1250
        let jobsA = Array<Future<Unit>>(WRITERS, repeat: unsafe { zeroValue<Future<Unit>>() })
        for (t in 0..WRITERS) {
            jobsA[t] = spawn {
                for (i in 0..PER) {
                    let k = t * PER + i
                    chmA.add(k, k)
                    chmA.entryView(k, { ev => ev.value = Some(k * 2) })
                }
            }
        }
        for (t in 0..WRITERS) { jobsA[t].get() }
        var stale = 0
        for (k in 0..WRITERS * PER) {
            let g = chmA.get(k)
            if (g.isNone() || g.getOrThrow() != k * 2) { stale += 1 }
        }
        @Expect(chmA.size, WRITERS * PER)
        @Expect(stale, 0)
    }

    @TestCase
    func entryViewWriteVsRemoveXorInvariant(): Unit {
        let chmB = ConcurrentHashMap<Int64, Int64>()
        let KEYS = 2000
        for (k in 0..KEYS) { chmB.add(k, k) }
        let jobsB = Array<Future<Unit>>(8, repeat: unsafe { zeroValue<Future<Unit>>() })
        for (t in 0..4) {
            jobsB[t] = spawn {
                for (k in 0..KEYS) {
                    chmB.entryView(k, { ev => ev.value = Some(k + KEYS) })
                }
            }
        }
        for (t in 4..8) {
            jobsB[t] = spawn {
                for (k in 0..KEYS) {
                    let _ = chmB.remove(k)
                }
            }
        }
        for (t in 0..8) { jobsB[t].get() }
        var oldResidue = 0
        var accounted = 0
        for (k in 0..KEYS) {
            let g = chmB.get(k)
            if (g.isNone()) {
                accounted += 1
            } else if (g.getOrThrow() == k + KEYS) {
                accounted += 1
            } else {
                oldResidue += 1
            }
        }
        @Expect(oldResidue, 0)
        @Expect(accounted, KEYS)
    }

    @TestCase
    func entryViewMutatorsVsWeakIteratorClean(): Unit {
        let chmC = ConcurrentHashMap<Int64, Int64>()
        for (k in 0..5000) { chmC.add(k, k) }
        let anomalies = ArrayList<String>()
        let stopC = AtomicBool(false)
        let observer = spawn {
            try {
                while (!stopC.load()) {
                    let seen = HashSet<Int64>()
                    for (kv in chmC) {
                        let k = kv[0]
                        if (k < 0 || k >= 5000) { anomalies.add("alien") }
                        if (!seen.add(k)) { anomalies.add("dup") }
                    }
                }
            } catch (e: Exception) {
                anomalies.add("threw")
            }
        }
        let mutators = Array<Future<Unit>>(4, repeat: unsafe { zeroValue<Future<Unit>>() })
        for (t in 0..4) {
            mutators[t] = spawn {
                for (k in 0..5000) {
                    chmC.entryView(k, { ev => ev.value = Some(k + 5000) })
                }
            }
        }
        for (t in 0..4) { mutators[t].get() }
        stopC.store(true)
        observer.get()
        @Expect(anomalies.size, 0)
        var staleC = 0
        for (k in 0..5000) {
            if (chmC.get(k).getOrThrow() != k + 5000) { staleC += 1 }
        }
        @Expect(staleC, 0)
    }

    @TestCase
    func entryViewMissingBranchSetOncePerKey(): Unit {
        let chmD = ConcurrentHashMap<Int64, Int64>()
        let winners = ArrayList<Int64>()
        let putter = spawn {
            for (k in 0..2000) {
                chmD.entryView(k, { ev =>
                    if (ev.value.isNone()) {
                        winners.add(k)
                    }
                    ev.value = Some(1)
                })
            }
        }
        let putter2 = spawn {
            for (k in 0..2000) {
                chmD.entryView(k, { ev =>
                    if (ev.value.isNone()) {
                        winners.add(k)
                    }
                    ev.value = Some(1)
                })
            }
        }
        putter.get()
        putter2.get()
        @Expect(chmD.size, 2000)
        let winSet = HashSet<Int64>()
        var dupWin = false
        for (k in winners) {
            if (!winSet.add(k)) { dupWin = true }
        }
        @Expect(dupWin, false)
        @Expect(winSet.size, 2000)
    }
}
