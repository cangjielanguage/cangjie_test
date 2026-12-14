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

class BoolH {
    var v: Bool = false
}

class I64H {
    var v: Int64 = 0
}

class WaitResult {
    var elapsedMs: Int64 = 0
    var got: Bool = false
    var pending: Bool = false
}

func inRange(v: Int64, lo: Int64, hi: Int64): Bool {
    return v >= lo && v <= hi
}

@Test
class TestCancelBlock {
    @TestCase
    func lockAfterCancel(): Unit {
        let mA = Mutex()
        let doneA = BoolH()
        mA.lock()
        let a2 = spawn { =>
            mA.lock()
            doneA.v = Thread.currentThread.hasPendingCancellation
            mA.unlock()
            return 2
        }
        sleep(50 * Duration.millisecond)
        a2.cancel()
        let t0 = MonoTime.now()
        mA.unlock()
        let r2 = a2.get()
        let dt = (MonoTime.now() - t0).toMilliseconds()
        @Expect(r2, 2)
        @Expect(doneA.v, true)
        @Expect(dt < 3000, true)
    }

    @TestCase
    func condNotifyWins(): Unit {
        let mB = Mutex()
        let rb = WaitResult()
        mB.lock()
        let condB = mB.condition()
        let b1 = spawn { =>
            mB.lock()
            let t0 = MonoTime.now()
            let got = condB.wait(timeout: 2 * Duration.second)
            rb.elapsedMs = (MonoTime.now() - t0).toMilliseconds()
            rb.got = got
            rb.pending = Thread.currentThread.hasPendingCancellation
            mB.unlock()
            return 1
        }
        mB.unlock()
        sleep(100 * Duration.millisecond)
        b1.cancel()
        sleep(100 * Duration.millisecond)
        mB.lock()
        condB.notify()
        mB.unlock()
        b1.get()
        @Expect(rb.got, true)
        @Expect(rb.pending, true)
        @Expect(inRange(rb.elapsedMs, 150, 2000), true)
    }

    @TestCase
    func monitorNotifyWins(): Unit {
        let monC = Monitor()
        let rc = WaitResult()
        let c1 = spawn { =>
            monC.lock()
            let t0 = MonoTime.now()
            let got = monC.wait(timeout: 2 * Duration.second)
            rc.elapsedMs = (MonoTime.now() - t0).toMilliseconds()
            rc.got = got
            monC.unlock()
            return 1
        }
        sleep(100 * Duration.millisecond)
        c1.cancel()
        sleep(100 * Duration.millisecond)
        monC.lock()
        monC.notify()
        monC.unlock()
        c1.get()
        @Expect(rc.got, true)
        @Expect(inRange(rc.elapsedMs, 150, 2000), true)
    }

    @TestCase
    func getNotInterrupted(): Unit {
        let d1 = spawn { =>
            sleep(500 * Duration.millisecond)
            return 42
        }
        let dtD = I64H()
        let vD = I64H()
        let d2 = spawn { =>
            let t0 = MonoTime.now()
            let v = d1.get()
            dtD.v = (MonoTime.now() - t0).toMilliseconds()
            vD.v = v
            return 1
        }
        sleep(100 * Duration.millisecond)
        d2.cancel()
        d2.get()
        @Expect(vD.v, 42)
        @Expect(inRange(dtD.v, 400, 2000), true)
    }

    @TestCase
    func semAfterCancel(): Unit {
        let semE = Semaphore(1)
        let dtE = I64H()
        semE.acquire()
        let e1 = spawn { =>
            let t0 = MonoTime.now()
            semE.acquire()
            dtE.v = (MonoTime.now() - t0).toMilliseconds()
            return 1
        }
        sleep(100 * Duration.millisecond)
        e1.cancel()
        let rel = spawn { =>
            sleep(300 * Duration.millisecond)
            semE.release()
            return 1
        }
        rel.get()
        e1.get()
        @Expect(inRange(dtE.v, 250, 2500), true)
    }

    @TestCase
    func waitIgnoresCancelFlag(): Unit {
        let mF = Mutex()
        mF.lock()
        let condF = mF.condition()
        mF.unlock()
        let rf = WaitResult()
        let f2 = spawn { =>
            mF.lock()
            let t0 = MonoTime.now()
            let got = condF.wait(timeout: 2 * Duration.second)
            rf.elapsedMs = (MonoTime.now() - t0).toMilliseconds()
            rf.got = got
            mF.unlock()
            return 1
        }
        sleep(50 * Duration.millisecond)
        f2.cancel()
        f2.get()
        @Expect(rf.got, false)
        @Expect(inRange(rf.elapsedMs, 1900, 5000), true)
    }
}
