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

class I64Holder {
    var v: Int64 = 0
}

func probeS(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

func probeV(body: () -> Int64): String {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestConcurrencyJsr166 {
    @TestCase
    func cancelContract(): Unit {
        let f = spawn { =>
            sleep(50 * Duration.millisecond)
            return 777
        }
        f.cancel()
        @Expect(f.get(), 777)
        @Expect(probeS({ => f.cancel() }), "NO-THROW")
        @Expect(f.get(), 777)
        @Expect(probeS({ => f.cancel(); f.cancel() }), "NO-THROW")
    }

    @TestCase
    func cancelEarlyReturn(): Unit {
        let f = spawn { =>
            if (Thread.currentThread.hasPendingCancellation) { return -1 }
            sleep(50 * Duration.millisecond)
            return 888
        }
        f.cancel()
        let v = f.get()
        @Expect(v == -1 || v == 888, true)
    }

    @TestCase
    func getZeroInfiniteBlock(): Unit {
        let f = spawn { =>
            sleep(2 * Duration.second)
            return 1
        }
        @Expect(f.get(Duration.Zero), 1)
        @Expect(f.get(), 1)
    }

    @TestCase
    func dualWaiters(): Unit {
        let f = spawn { =>
            sleep(100 * Duration.millisecond)
            return 99
        }
        let waiter = spawn { => f.get() }
        @Expect(waiter.get(), 99)
        @Expect(f.get(), 99)
    }

    @TestCase
    func hbMemoryVisibility(): Unit {
        let arr = Array<Int64>(1, repeat: 0)
        let holder = I64Holder()
        var hbFail = 0
        for (i in 0..100) {
            let fi = spawn { =>
                arr[0] = i * 3
                holder.v = i * 7
                return i
            }
            if (fi.get() != i) { hbFail++ }
            if (arr[0] != i * 3) { hbFail++ }
            if (holder.v != i * 7) { hbFail++ }
        }
        @Expect(hbFail, 0)
    }

    @TestCase
    func identityAndNested(): Unit {
        let f = spawn { => Thread.currentThread.id }
        @Expect(f.thread.id == f.get(), true)
        let outer = spawn { =>
            let inner = spawn { => 41 }
            return inner.get() + 1
        }
        @Expect(outer.get(), 42)
    }

    @TestCase
    func threadLocalRestore(): Unit {
        let tl = ThreadLocal<Int64>()
        tl.set(Some(5))
        tl.set(None)
        @Expect(tl.get().isNone(), true)
        tl.set(Some(6))
        @Expect(tl.get().getOrThrow(), 6)
    }

    @TestCase
    func atomicOverflowWrap(): Unit {
        let amax = AtomicInt64(0x7FFF_FFFF_FFFF_FFFF)
        @Expect(amax.fetchAdd(1), 0x7FFF_FFFF_FFFF_FFFF)
        @Expect(amax.load(), -0x8000_0000_0000_0000)
        let amin = AtomicInt64(-0x8000_0000_0000_0000)
        @Expect(amin.fetchSub(1), -0x8000_0000_0000_0000)
        @Expect(amin.load(), 0x7FFF_FFFF_FFFF_FFFF)
    }

    @TestCase
    func taskPressureAndGenerics(): Unit {
        var seqFail = 0
        for (i in 0..100) {
            let fi = spawn { => i * i }
            if (fi.get() != i * i) { seqFail++ }
        }
        @Expect(seqFail, 0)
        let j1 = spawn { => println("cc-j-unit") }
        j1.get()
        @Expect(probeS({ => j1.get() }), "NO-THROW")
        let j2 = spawn { => Some(7) }
        @Expect(j2.get().getOrThrow(), 7)
        let j3 = spawn { => (1, "a") }
        let j3v = j3.get()
        @Expect(j3v[0] == 1 && j3v[1] == "a", true)
    }
}
