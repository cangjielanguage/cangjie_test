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

import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

class BoolD {
    var v: Bool = false
}

func inRange(v: Int64, lo: Int64, hi: Int64): Bool {
    return v >= lo && v <= hi
}

@Test
class TestDeadlock {
    @TestCase
    func dumpVisible(): Unit {
        let mA = Mutex()
        let mB = Mutex()
        let t1 = spawn { =>
            mA.lock()
            sleep(300 * Duration.millisecond)
            mB.lock()
            mB.unlock()
            mA.unlock()
            return 1
        }
        let t2 = spawn { =>
            mB.lock()
            sleep(300 * Duration.millisecond)
            mA.lock()
            mA.unlock()
            mB.unlock()
            return 2
        }
        sleep(600 * Duration.millisecond)
        let snaps = ThreadSnapshot.dumpAllThreads()
        var dlFound = 0
        var framesOk = true
        for (s in snaps) {
            if (s.id == t1.thread.id || s.id == t2.thread.id) {
                dlFound += 1
                if ("${s.state}" != "Pending") { framesOk = false }
                if (s.stackTrace.size != 2) { framesOk = false }
                if (!s.stackTrace[0].fileName.contains("test_deadlock")) { framesOk = false }
            }
        }
        @Expect(dlFound, 2)
        @Expect(framesOk, true)

        let t0 = MonoTime.now()
        var threw = false
        try {
            t1.get(300 * Duration.millisecond)
        } catch (e: TimeoutException) {
            threw = true
        }
        let dt = (MonoTime.now() - t0).toMilliseconds()
        @Expect(threw, true)
        @Expect(inRange(dt, 250, 1500), true)

        t1.cancel()
        t2.cancel()
        var threw2 = false
        try {
            t1.get(300 * Duration.millisecond)
        } catch (e: TimeoutException) {
            threw2 = true
        }
        @Expect(threw2, true)

        sleep(200 * Duration.millisecond)
        var stillPending = 0
        for (s in ThreadSnapshot.dumpAllThreads()) {
            if (s.id == t1.thread.id || s.id == t2.thread.id) { stillPending += 1 }
        }
        @Expect(stillPending, 2)
    }

    @TestCase
    func condWaitPending(): Unit {
        let mD = Mutex()
        mD.lock()
        let condD = mD.condition()
        mD.unlock()
        let t3 = spawn { =>
            mD.lock()
            let got = condD.wait(timeout: 30 * Duration.second)
            mD.unlock()
            return got
        }
        sleep(300 * Duration.millisecond)
        var dState = ""
        for (s in ThreadSnapshot.dumpAllThreads()) {
            if (s.id == t3.thread.id) { dState = "${s.state}" }
        }
        @Expect(dState, "Pending")
    }
}
