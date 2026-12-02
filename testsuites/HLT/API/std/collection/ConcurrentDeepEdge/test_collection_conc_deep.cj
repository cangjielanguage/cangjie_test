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

class Boom <: Exception {
    public init() {
        super("boom")
    }
}

class IntBox {
    var v: Int64 = 0
}

@Test
class TestConcurrentDeep {
    @TestCase
    func chmResizeRace100kComplete(): Unit {
        let chm = ConcurrentHashMap<Int64, Int64>()
        let WRITERS = 8
        let PER = 12500
        let iterFails = ArrayList<String>()
        let jobs = Array<Future<Unit>>(WRITERS, repeat: unsafe { zeroValue<Future<Unit>>() })
        let observers = Array<Future<Unit>>(4, repeat: unsafe { zeroValue<Future<Unit>>() })
        let stopFlag = AtomicBool(false)
        for (o in 0..4) {
            observers[o] = spawn {
                var localDup = false
                var localAlien = false
                var threw = false
                try {
                    while (!stopFlag.load()) {
                        let seen = HashSet<Int64>()
                        for (kv in chm) {
                            let k = kv[0]
                            if (k < 0 || k >= WRITERS * PER) { localAlien = true }
                            if (!seen.add(k)) { localDup = true }
                        }
                    }
                } catch (e: Exception) {
                    threw = true
                }
                if (localDup) { iterFails.add("dup") }
                if (localAlien) { iterFails.add("alien") }
                if (threw) { iterFails.add("threw") }
            }
        }
        for (t in 0..WRITERS) {
            jobs[t] = spawn {
                for (i in 0..PER) {
                    chm.add(t * PER + i, i)
                }
            }
        }
        for (t in 0..WRITERS) { jobs[t].get() }
        stopFlag.store(true)
        for (o in 0..4) { observers[o].get() }
        var missing = 0
        for (k in 0..WRITERS * PER) {
            if (!chm.contains(k)) { missing += 1 }
        }
        @Expect(chm.size, WRITERS * PER)
        @Expect(missing, 0)
        @Expect(iterFails.size, 0)
    }

    @TestCase
    func chmEntryViewConcurrentThrowNotPersisted(): Unit {
        let chm2 = ConcurrentHashMap<Int64, Int64>()
        for (k in 0..250) { chm2.add(k, k) }
        let throwJobs = Array<Future<Unit>>(4, repeat: unsafe { zeroValue<Future<Unit>>() })
        for (t in 0..4) {
            throwJobs[t] = spawn {
                for (k in 0..250) {
                    try {
                        chm2.entryView(k, { ev => ev.value = Some(999); throw Boom() })
                    } catch (e: Exception) { }
                }
            }
        }
        for (t in 0..4) { throwJobs[t].get() }
        var persisted = 0
        for (k in 0..250) {
            if (chm2.get(k).getOrThrow() != k) { persisted += 1 }
        }
        @Expect(persisted, 0)
        @Expect(chm2.size, 250)
    }

    @TestCase
    func abqProducerDrainerRaceIntegrity(): Unit {
        let abq = ArrayBlockingQueue<Int64>(100)
        let abqDone = AtomicBool(false)
        let drained = IntBox()
        let producer = spawn {
            for (i in 0..1000) {
                abq.add(i)
            }
            abqDone.store(true)
        }
        let drainer = spawn {
            while (!abqDone.load()) {
                if (abq.tryRemove().isSome()) {
                    drained.v += 1
                }
            }
        }
        producer.get()
        drainer.get()
        while (abq.size > 0) {
            if (abq.tryRemove().isSome()) {
                drained.v += 1
            }
        }
        @Expect(abq.size, 0)
        @Expect(drained.v, 1000)
    }

    @TestCase
    func lbqProducerDrainerRaceIntegrity(): Unit {
        let lbq = LinkedBlockingQueue<Int64>(100)
        let lbqDone = AtomicBool(false)
        let drained = IntBox()
        let producer = spawn {
            for (i in 0..1000) {
                lbq.add(i)
            }
            lbqDone.store(true)
        }
        let drainer = spawn {
            while (!lbqDone.load()) {
                if (lbq.tryRemove().isSome()) {
                    drained.v += 1
                }
            }
        }
        producer.get()
        drainer.get()
        while (lbq.size > 0) {
            if (lbq.tryRemove().isSome()) {
                drained.v += 1
            }
        }
        @Expect(lbq.size, 0)
        @Expect(drained.v, 1000)
    }
}
