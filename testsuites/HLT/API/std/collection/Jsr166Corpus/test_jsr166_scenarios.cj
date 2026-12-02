/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.collection.*
import std.collection.concurrent.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestJsr166Scenarios {
    @TestCase
    func clqWeakIterationUnderReaping(): Unit {
        let observed = ConcurrentHashMap<Int64, Int64>()
        var clqThrew = ""
        let cq = ConcurrentLinkedQueue<Int64>()
        for (i in 0..1000) {
            cq.add(i)
        }
        let reaper = spawn {
            var n = 0
            while (n < 500) {
                if (cq.remove().isSome()) {
                    n += 1
                }
            }
        }
        var seen = 0
        try {
            for (v in cq) {
                let _ = observed.add(v, 1)
                seen += 1
            }
        } catch (e: Exception) {
            clqThrew = e.toString()
        }
        reaper.get()
        @Expect(clqThrew == "", true)
        @Expect(observed.size, seen)
        var inRange = true
        for (kv in observed) {
            let (k, _) = kv
            if (k < 0 || k >= 1000) {
                inRange = false
            }
        }
        @Expect(inRange, true)
        @Expect(cq.size, 500)
    }

    @TestCase
    func clqIteratorIndependence(): Unit {
        let cq2 = ConcurrentLinkedQueue<Int64>()
        for (i in 0..100) {
            cq2.add(i)
        }
        let it1 = cq2.iterator()
        var c1 = 0
        while (c1 < 50 && let Some(v) <- it1.next()) {
            let _ = v
            c1 += 1
        }
        let it2 = cq2.iterator()
        var c2 = 0
        while (let Some(v) <- it2.next()) {
            let _ = v
            c2 += 1
        }
        @Expect(c2, 100)
        var c1r = 0
        while (let Some(v) <- it1.next()) {
            let _ = v
            c1r += 1
        }
        @Expect(c1r, 50)
    }

    @TestCase
    func abqCapacityPrecisionFifo(): Unit {
        let q = ArrayBlockingQueue<Int64>(3)
        q.add(1)
        q.add(2)
        q.add(3)
        @Expect(q.tryAdd(4), false)
        let r1 = q.remove(Duration.millisecond * 10)
        @Expect(r1.getOrThrow(), 1)
        @Expect(q.tryAdd(4), true)
        @Expect(q.remove(Duration.millisecond * 10).getOrThrow(), 2)
        @Expect(q.remove(Duration.millisecond * 10).getOrThrow(), 3)
        @Expect(q.remove(Duration.millisecond * 10).getOrThrow(), 4)
    }

    @TestCase
    func abqCapacityOneFourConsumersIntegrity(): Unit {
        let q1 = ArrayBlockingQueue<Int64>(1)
        let total = 400
        let consumed = AtomicInt64(0)
        let cnts = ConcurrentHashMap<Int64, Int64>()
        let prod = spawn {
            for (i in 0..total) {
                q1.add(i)
            }
        }
        let cjobs = Array<Future<Unit>>(4, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (c in 0..4) {
            cjobs[c] = spawn {
                var polls = 0
                while (consumed.load() < total && polls < 400) {
                    let got = q1.remove(Duration.millisecond * 20)
                    if (let Some(v) <- got) {
                        let _ = consumed.fetchAdd(1)
                        let _ = cnts.add(v, 1)
                    } else {
                        polls += 1
                    }
                }
            }
        }
        for (c in 0..4) {
            cjobs[c].get()
        }
        prod.get()
        while (q1.tryRemove().isSome()) {
            let _ = consumed.fetchAdd(1)
        }
        @Expect(consumed.load(), total)
        @Expect(cnts.size, total)
    }

    @TestCase
    func chmReplaceRemoveRaceInvariant(): Unit {
        var raceInv = true
        var rounds = 0
        var absentCnt = 0
        var replacedCnt = 0
        while (rounds < 100) {
            let m = ConcurrentHashMap<Int64, Int64>()
            m.add(1, 10)
            let jr = spawn {
                let _ = m.replace(1, {
                    v => v > 0
                }, {
                    v => v * 2
                })
            }
            let jd = spawn {
                let _ = m.remove(1)
            }
            jr.get()
            jd.get()
            let after = m.get(1)
            if (after.isNone()) {
                absentCnt += 1
            } else if (after.getOrThrow() == 20) {
                replacedCnt += 1
            } else {
                raceInv = false
            }
            rounds += 1
        }
        @Expect(raceInv, true)
        @Expect(absentCnt + replacedCnt, 100)
    }

    @TestCase
    func chmAddIfAbsentRemoveRaceInvariant(): Unit {
        var iaInv = true
        var iaRounds = 0
        var absentIa = 0
        var addedIa = 0
        while (iaRounds < 100) {
            let m2 = ConcurrentHashMap<Int64, Int64>()
            m2.add(1, iaRounds)
            let ja = spawn {
                let _ = m2.addIfAbsent(1, 999)
            }
            let jb = spawn {
                let _ = m2.remove(1)
            }
            ja.get()
            jb.get()
            let after2 = m2.get(1)
            if (after2.isNone()) {
                absentIa += 1
            } else if (after2.getOrThrow() == 999) {
                addedIa += 1
            } else {
                iaInv = false
            }
            iaRounds += 1
        }
        @Expect(iaInv, true)
        @Expect(absentIa + addedIa, 100)
    }

    @TestCase
    func chmConcurrentAddThenIterateCount(): Unit {
        let m3 = ConcurrentHashMap<Int64, Int64>()
        let PN = 4
        let PNK = 250
        let pjobs = Array<Future<Unit>>(PN, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (t in 0..PN) {
            pjobs[t] = spawn {
                for (i in 0..PNK) {
                    m3.add(t * PNK + i, i)
                }
            }
        }
        for (t in 0..PN) {
            pjobs[t].get()
        }
        var iterCount = 0
        for (kv in m3) {
            let (k, v) = kv
            if (k >= 0 && k < PN * PNK && v < PNK) {
                iterCount += 1
            }
        }
        @Expect(iterCount, PN * PNK)
        @Expect(m3.size, PN * PNK)
    }
}
