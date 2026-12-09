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

import std.unittest.*
import std.unittest.testmacro.*
import std.time.*
import std.sync.*
import std.collection.*

@Test
class TestThreadSnapshotDeep {
    @TestCase
    func dumpCurrentThreadMatchesCurrentThread(): Unit {
        let cur = Thread.currentThread
        let snap = ThreadSnapshot.dumpCurrentThread()
        @Expect(snap.id, cur.id)
        @Expect(snap.name, cur.name)
        @Expect("${snap.state}", "Running")
        @Expect(snap.stackTrace.size >= 1, true)
    }

    @TestCase
    func dumpAllThreadsContainsCurrent(): Unit {
        let cur = Thread.currentThread
        let all = ThreadSnapshot.dumpAllThreads()
        @Expect(all.size >= 1, true)
        var found = false
        for (s in all) {
            if (s.id == cur.id) { found = true }
        }
        @Expect(found, true)
    }

    @TestCase
    func threadNameMutPropRoundtrip(): Unit {
        let cur = Thread.currentThread
        let old = cur.name
        cur.name = "HuntMain"
        @Expect(cur.name, "HuntMain")
        @Expect(ThreadSnapshot.dumpCurrentThread().name, "HuntMain")
        cur.name = old
        @Expect(cur.name, old)
    }

    @TestCase
    func cancelSignalVisibleInTask(): Unit {
        @Expect(Thread.currentThread.hasPendingCancellation, false)
        let f = spawn {
            sleep(Duration.millisecond * 150)
            return Thread.currentThread.hasPendingCancellation
        }
        sleep(Duration.millisecond * 30)
        f.cancel()
        @Expect(f.get(), true)
        @Expect(f.thread.id != Thread.currentThread.id, true)
    }

    @TestCase
    func threadLocalIsolatedAcrossThreads(): Unit {
        let tl = ThreadLocal<Int64>()
        tl.set(1)
        let sawNone = Box<Bool>(false)
        let t = spawn {
            match (tl.get()) {
                case Some(v) => sawNone.value = false
                case None => sawNone.value = true
            }
            tl.set(7)
        }
        t.get()
        @Expect(sawNone.value, true)
        @Expect(tl.get().getOrThrow(), 1)
    }

    @TestCase
    func threadLocalFourThreadsIndependent(): Unit {
        let tl = ThreadLocal<Int64>()
        let results = ArrayList<Future<Int64>>()
        for (i in 0..4) {
            results.add(spawn {
                var local: Int64 = 0
                for (j in 0..500) {
                    local = local + 1
                }
                tl.set(local)
                return tl.get().getOrThrow()
            })
        }
        var allOk = true
        for (i in 0..4) {
            if (results[i].get() != 500) { allOk = false }
        }
        @Expect(allOk, true)
    }

    @TestCase
    func atomicExactness(): Unit {
        let a = AtomicInt64(0)
        @Expect(a.fetchAdd(5), 0)
        @Expect(a.load(), 5)
        @Expect(a.fetchSub(2), 5)
        @Expect(a.load(), 3)
        @Expect(a.swap(100), 3)
        @Expect(a.load(), 100)
        @Expect(a.compareAndSwap(100, 42), true)
        @Expect(a.load(), 42)
        @Expect(a.compareAndSwap(100, 7), false)
        @Expect(a.load(), 42)
        let aInc = AtomicInt64(0)
        let fs = ArrayList<Future<Unit>>()
        for (i in 0..4) {
            fs.add(spawn {
                for (j in 0..500) {
                    let _ = aInc.fetchAdd(1)
                }
            })
        }
        for (i in 0..4) {
            fs[i].get()
        }
        @Expect(aInc.load(), 2000)
    }

    @TestCase
    func sleepZeroReturnsImmediately(): Unit {
        let t0 = MonoTime.now()
        sleep(Duration.Zero)
        @Expect(MonoTime.now() - t0 < Duration.millisecond * 100, true)
    }
}
