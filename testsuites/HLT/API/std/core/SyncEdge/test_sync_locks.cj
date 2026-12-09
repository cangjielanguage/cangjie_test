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
import std.sync.*
import std.time.*

class IntHolder {
    var v: Int64 = 0
    var flag = false
}

func probeS(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return e.toString()
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestSyncLocks {
    @TestCase
    func mutexContract(): Unit {
        let m = Mutex()
        m.lock()
        m.lock()
        m.unlock()
        m.unlock()
        @Expect(probeS({ => m.unlock() }).contains("IllegalSynchronizationStateException"), true)
        let m2 = Mutex()
        m2.lock()
        let fUn = spawn { => probeS({ => m2.unlock() }) }
        @Expect(fUn.get().contains("IllegalSynchronizationStateException"), true)
        m2.unlock()
    }

    @TestCase
    func monitorWaitContract(): Unit {
        let mon = Monitor()
        @Expect(probeS({ => mon.wait(timeout: 100 * Duration.millisecond) }).contains("IllegalSynchronizationStateException"), true)
        mon.lock()
        @Expect(probeS({ => mon.wait(timeout: Duration.Zero) }).contains("IllegalArgumentException"), true)
        @Expect(probeS({ => mon.wait(timeout: -1 * Duration.millisecond) }).contains("IllegalArgumentException"), true)
        @Expect(mon.wait(timeout: 30 * Duration.millisecond), false)
        mon.unlock()
    }

    @TestCase
    func lostWakeup(): Unit {
        let mon = Monitor()
        mon.lock()
        mon.notify()
        mon.notifyAll()
        mon.unlock()
        mon.lock()
        @Expect(mon.wait(timeout: 60 * Duration.millisecond), false)
        mon.unlock()
    }

    @TestCase
    func notifyWakesAndReleases(): Unit {
        let mon = Monitor()
        let holder = IntHolder()
        let f = spawn { =>
            mon.lock()
            holder.v = 1
            mon.wait(timeout: 1000 * Duration.millisecond)
            holder.v = 2
            mon.unlock()
        }
        sleep(60 * Duration.millisecond)
        @Expect(holder.v, 1)
        mon.lock()
        mon.notify()
        mon.unlock()
        f.get()
        @Expect(holder.v, 2)
    }

    @TestCase
    func waitReentrancyLevel(): Unit {
        let mon = Monitor()
        let f = spawn { =>
            mon.lock()
            mon.lock()
            mon.wait(timeout: 800 * Duration.millisecond)
            mon.unlock()
            mon.unlock()
        }
        sleep(60 * Duration.millisecond)
        let otherGot = mon.tryLock()
        if (otherGot) {
            mon.notify()
            mon.unlock()
        }
        f.get()
        @Expect(otherGot, true)
    }

    @TestCase
    func noSpuriousWakeups(): Unit {
        let mon = Monitor()
        var trueReturns = 0
        for (_ in 0..100) {
            mon.lock()
            if (mon.wait(timeout: 30 * Duration.millisecond)) { trueReturns++ }
            mon.unlock()
        }
        @Expect(trueReturns, 0)
    }

    @TestCase
    func conditionSemantics(): Unit {
        let m = Mutex()
        m.lock()
        let c = m.condition()
        m.unlock()
        @Expect(probeS({ => c.wait(timeout: 50 * Duration.millisecond) }).contains("IllegalSynchronizationStateException"), true)
        m.lock()
        c.waitUntil({ => true })
        m.unlock()
        let holder = IntHolder()
        let f = spawn { =>
            m.lock()
            holder.flag = true
            c.notify()
            m.unlock()
        }
        m.lock()
        @Expect(c.waitUntil({ => holder.flag }, timeout: 1000 * Duration.millisecond), true)
        m.unlock()
        @Expect(holder.flag, true)
        f.get()
    }

    @TestCase
    func semaphoreContract(): Unit {
        let s = Semaphore(2)
        @Expect(s.count, 2)
        s.acquire(amount: 1)
        @Expect(s.count, 1)
        @Expect(s.tryAcquire(amount: 1), true)
        @Expect(s.tryAcquire(amount: 1), false)
        s.release(amount: 2)
        @Expect(s.count, 2)
        let s0 = Semaphore(0)
        @Expect(probeS({ => s0.tryAcquire(amount: 1) }).contains("IllegalArgumentException"), true)
        @Expect(s0.tryAcquire(amount: 0), true)
        @Expect(probeS({ => let _ = Semaphore(-1) }).contains("IllegalArgumentException"), true)
    }

    @TestCase
    func barrierRendezvous(): Unit {
        let b = Barrier(3)
        let holder = IntHolder()
        let b1 = spawn { => b.wait(timeout: 1000 * Duration.millisecond); holder.v += 1 }
        let b2 = spawn { => b.wait(timeout: 1000 * Duration.millisecond); holder.v += 1 }
        sleep(60 * Duration.millisecond)
        b.wait(timeout: 1000 * Duration.millisecond)
        b1.get()
        b2.get()
        @Expect(holder.v, 2)
        holder.v = 0
        let b3 = spawn { => b.wait(timeout: 1000 * Duration.millisecond); holder.v += 1 }
        let b4 = spawn { => b.wait(timeout: 1000 * Duration.millisecond); holder.v += 1 }
        sleep(60 * Duration.millisecond)
        b.wait(timeout: 1000 * Duration.millisecond)
        b3.get()
        b4.get()
        @Expect(holder.v, 2)
    }

    @TestCase
    func readWriteLock(): Unit {
        let rw = ReadWriteLock(fair: false)
        @Expect(rw.isFair(), false)
        let rl = rw.readLock
        let wl = rw.writeLock
        rl.lock()
        let j1 = spawn { => rl.lock(); sleep(80 * Duration.millisecond); rl.unlock() }
        sleep(30 * Duration.millisecond)
        let j2 = spawn { =>
            let ok = rl.tryLock()
            if (ok) { sleep(30 * Duration.millisecond); rl.unlock() }
            ok
        }
        sleep(60 * Duration.millisecond)
        @Expect(j2.get(), true)
        rl.unlock()
        j1.get()
        wl.lock()
        let j3 = spawn { => wl.tryLock() }
        sleep(30 * Duration.millisecond)
        @Expect(j3.get(), false)
        wl.unlock()
    }

    @TestCase
    func syncCounter(): Unit {
        let c0 = SyncCounter(0)
        c0.dec()
        @Expect(c0.count, 0)
        let c2 = SyncCounter(2)
        let k1 = spawn { => c2.dec(); c2.dec() }
        c2.waitUntilZero(timeout: 1000 * Duration.millisecond)
        @Expect(c2.count, 0)
        k1.get()
    }

    @TestCase
    func timerAfter(): Unit {
        let holder = IntHolder()
        let l1 = spawn { =>
            Timer.after(50 * Duration.millisecond, { =>
                holder.v = 9
                return None<Duration>
            })
            sleep(300 * Duration.millisecond)
        }
        l1.get()
        @Expect(holder.v, 9)
    }
}
