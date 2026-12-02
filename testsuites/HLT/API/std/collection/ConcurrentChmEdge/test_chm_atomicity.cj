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
import std.unittest.*
import std.unittest.testmacro.*

func noopChmKV(k: Int64, v: Int64): Unit {
    let _ = k
    let _ = v
}

@Test
class TestChmAtomicity {
    @TestCase
    func addIfAbsentRaceSingleWinnerPerKey(): Unit {
        let N = 8
        let T = 200
        let m = ConcurrentHashMap<Int64, Int64>()
        let jobs = Array<Future<Unit>>(N, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (t in 0..N) {
            jobs[t] = spawn {
                for (r in 0..T) {
                    let _ = m.addIfAbsent(r, t)
                }
            }
        }
        for (t in 0..N) {
            jobs[t].get()
        }
        @Expect(m.size, T)
        var inRange = true
        for (kv in m) {
            let (k, v) = kv
            if (v < 0 || v >= N) {
                inRange = false
            }
        }
        @Expect(inRange, true)
    }

    @TestCase
    func entryViewConcurrentIncrementExact(): Unit {
        let m2 = ConcurrentHashMap<Int64, Int64>()
        m2.add(0, 0)
        let M = 4
        let K = 500
        let jobs2 = Array<Future<Unit>>(M, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (t in 0..M) {
            jobs2[t] = spawn {
                for (i in 0..K) {
                    let _ = m2.entryView(0, {
                        e =>
                        let cur = e.value
                        let inc = match (cur) {
                            case Some(x) => Some(x + 1)
                            case None => Some(1)
                        }
                        e.value = inc
                    })
                }
            }
        }
        for (t in 0..M) {
            jobs2[t].get()
        }
        @Expect(m2.get(0).getOrThrow(), M * K)
    }

    @TestCase
    func removePredicateRaceExactlyOneSuccess(): Unit {
        var exactlyOne = true
        var rounds = 0
        while (rounds < 100) {
            let m3 = ConcurrentHashMap<Int64, Int64>()
            m3.add(1, 100)
            let wins = AtomicInt64(0)
            let done = AtomicInt64(0)
            let ja = spawn {
                if (m3.remove(1, {
                    v => v > 0
                }).isSome()) {
                    let _ = wins.fetchAdd(1)
                }
                let _ = done.fetchAdd(1)
            }
            let jb = spawn {
                if (m3.remove(1, {
                    v => v > 0
                }).isSome()) {
                    let _ = wins.fetchAdd(1)
                }
                let _ = done.fetchAdd(1)
            }
            ja.get()
            jb.get()
            if (done.load() != 2 || wins.load() != 1 || m3.contains(1)) {
                exactlyOne = false
            }
            rounds += 1
        }
        @Expect(exactlyOne, true)
    }

    @TestCase
    func concurrentAddSizeExactAndAllPresent(): Unit {
        let m4 = ConcurrentHashMap<Int64, Int64>()
        let PN = 8
        let PNK = 500
        let jobs4 = Array<Future<Unit>>(PN, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (t in 0..PN) {
            jobs4[t] = spawn {
                for (i in 0..PNK) {
                    m4.add(t * PNK + i, i)
                }
            }
        }
        for (t in 0..PN) {
            jobs4[t].get()
        }
        @Expect(m4.size, PN * PNK)
        var okAll = true
        for (t in 0..PN) {
            for (i in 0..PNK) {
                if (!m4.contains(t * PNK + i)) {
                    okAll = false
                }
            }
        }
        @Expect(okAll, true)
    }

    @TestCase
    func replaceEvalConcurrentNoLostUpdates(): Unit {
        let m6 = ConcurrentHashMap<Int64, Int64>()
        m6.add(1, 0)
        let R = 4
        let RR = 500
        let jobs6 = Array<Future<Unit>>(R, repeat: unsafe {
            zeroValue<Future<Unit>>()
        })
        for (t in 0..R) {
            jobs6[t] = spawn {
                for (i in 0..RR) {
                    let _ = m6.replace(1, {
                        v => v + 1
                    })
                }
            }
        }
        for (t in 0..R) {
            jobs6[t].get()
        }
        @Expect(m6.get(1).getOrThrow(), R * RR)
    }

    @TestCase
    func replacePredicateReturnsOldAndUpdates(): Unit {
        let m7 = ConcurrentHashMap<Int64, Int64>()
        m7.add(1, 10)
        let r7 = m7.replace(1, {
            v => v > 5
        }, {
            v => v * 2
        })
        @Expect(r7.getOrThrow(), 10)
        @Expect(m7.get(1).getOrThrow(), 20)
        let r8 = m7.replace(2, {
            v => v > 5
        }, {
            v => v * 2
        })
        @Expect(r8.isNone(), true)
        @Expect(m7.contains(2), false)
    }

    @TestCase
    func weaklyConsistentIterationNoCme(): Unit {
        let m5 = ConcurrentHashMap<Int64, Int64>()
        for (i in 0..100) {
            m5.add(i, i)
        }
        let putter = spawn {
            for (i in 100..1100) {
                m5.add(i, i)
            }
        }
        var observed = 0
        var badPair = false
        var threw = false
        try {
            for (kv in m5) {
                let (k, v) = kv
                if (k != v) {
                    badPair = true
                }
                observed += 1
            }
        } catch (e: Exception) {
            threw = true
        }
        putter.get()
        @Expect(threw, false)
        @Expect(badPair, false)
        @Expect(m5.size, 1100)
    }

    @TestCase
    func entryViewReturnsOldValue(): Unit {
        let m8 = ConcurrentHashMap<Int64, Int64>()
        m8.add(5, 50)
        let inner = AtomicInt64(-1)
        let pev = m8.entryView(5, {
            e =>
            let cur = e.value.getOrThrow()
            inner.store(cur)
        })
        @Expect(pev.getOrThrow(), 50)
        @Expect(inner.load(), 50)
    }
}
