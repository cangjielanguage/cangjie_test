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

func deepRec(n: Int64): Int64 {
    if (n <= 0) { return 0 }
    return 1 + deepRec(n - 1)
}

@When[os == "Windows"]
@Test
class TestConcStateDump {
    @TestCase
    func dumpAllThreadsSeesSleepingAndSpinning(): Unit {
        let tSleep = spawn {
            Thread.currentThread.name = "hunter-sleep"
            sleep(Duration.millisecond * 800)
        }
        let tSpin = spawn {
            Thread.currentThread.name = "hunter-spin"
            var x = 0
            while (x < 300000000) { x += 1 }
        }
        let cur = Thread.currentThread
        var sawSleep = false
        var sawSpin = false
        var sleepState = "?"
        var spinState = "?"
        var tries = 0
        while ((sleepState != "Pending" || spinState != "Running") && tries < 10 && tSpin.tryGet().isNone()) {
            let all = ThreadSnapshot.dumpAllThreads()
            for (s in all) {
                if (s.id == tSleep.thread.id) { sawSleep = true; sleepState = "${s.state}" }
                if (s.id == tSpin.thread.id) { sawSpin = true; spinState = "${s.state}" }
            }
            sleep(Duration.millisecond * 100)
            tries += 1
        }
        @Expect(sawSleep, true)
        @Expect(sawSpin, true)
        @Expect(sleepState, "Pending")
        @Expect(spinState, "Running")
        tSleep.get()
        tSpin.get()
    }

    @TestCase
    func terminatedThreadLeavesSnapshot(): Unit {
        let t = spawn { 1 }
        let tid = t.thread.id
        let _ = t.get()
        var seen = false
        let all = ThreadSnapshot.dumpAllThreads()
        for (s in all) {
            if (s.id == tid) { seen = true }
        }
        @Expect(seen, false)
    }

    @TestCase
    func snapshotNameMatchesThreadSelfSet(): Unit {
        let t = spawn {
            Thread.currentThread.name = "hunter-named"
            sleep(Duration.millisecond * 300)
        }
        sleep(Duration.millisecond * 100)
        var seen = false
        let all = ThreadSnapshot.dumpAllThreads()
        for (s in all) {
            if (s.id == t.thread.id && s.name == "hunter-named") { seen = true }
        }
        @Expect(seen, true)
        t.get()
    }

    @TestCase
    func taskStackLargerThanMain(): Unit {
        let f = spawn {
            var out = "NO-SOE@1M"
            try {
                let _ = deepRec(1000000)
            } catch (e: StackOverflowError) {
                out = "SOE@1M"
            }
            return out
        }
        @Expect(f.get(), "NO-SOE@1M")
    }

    @TestCase
    func taskSoeCatchableAt20M(): Unit {
        let f = spawn {
            var out = "NO-SOE"
            try {
                let _ = deepRec(20000000)
            } catch (e: StackOverflowError) {
                out = "CAUGHT-SOE"
            }
            return out
        }
        @Expect(f.get(), "CAUGHT-SOE")
    }

    @TestCase
    func taskOomCatchable(): Unit {
        let f = spawn {
            var out = "NO-OOM"
            try {
                let big = Array<UInt8>(900000000, { i => 0 })
                let _ = big.size
            } catch (e: OutOfMemoryError) {
                out = "CAUGHT-OOM"
            }
            return out
        }
        @Expect(f.get(), "CAUGHT-OOM")
    }

    @TestCase
    func uncaughtSoeRethrownViaGet(): Unit {
        Thread.handleUncaughtExceptionBy({ t: Thread, e: Exception => () })
        let f = spawn {
            let _ = deepRec(20000000)
            return 0
        }
        var rethrown = false
        try {
            f.get()
        } catch (e: StackOverflowError) {
            rethrown = true
        } catch (e: Exception) {
            rethrown = false
        }
        @Expect(rethrown, true)
        let f2 = spawn {
            let _ = deepRec(20000000)
            return 0
        }
        var rethrown2 = false
        try {
            f2.get(Duration.second * 60)
        } catch (e: StackOverflowError) {
            rethrown2 = true
        } catch (e: Exception) {
            rethrown2 = false
        }
        @Expect(rethrown2, true)
    }
}
