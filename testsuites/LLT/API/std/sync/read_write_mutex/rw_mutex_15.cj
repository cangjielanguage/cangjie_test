/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %f %cmp_opt -o %n.%suffix
// EXEC: %run %run_opt %n.%suffix | compare %f
// ASSERT: scan-not error

/*
 * Test description: Test the funcs in reentrant_read_write_mutex.cj
 * Under fair mode: reader A holds the read-lock, writer B and writer C queue up,
 *                  then reader D queues up. After reader A releases the read-lock,
 *                  all threads should finish their work instead of a permanent
 *                  deadlock (issue #1511: the woken reader D waits again because
 *                  writer C is still waiting, while writer C is never notified
 *                  by the released write-lock).
 * Test API:
 *   - ReadWriteLock(fair: true)
 */

internal import std.sync.*

main(): Unit {
    let rw = ReadWriteLock(fair: true)
    let finished = AtomicInt64(0)

    let holderAcquired = SyncCounter(1)
    let holderRelease = SyncCounter(1)

    let fHolder = spawn {
        synchronized(rw.readLock) {
            holderAcquired.dec()
            holderRelease.waitUntilZero()
        }
        finished.fetchAdd(1)
    }
    holderAcquired.waitUntilZero()
    // Reader A holds the read-lock now

    let fW1 = spawn {
        synchronized(rw.writeLock) {
            finished.fetchAdd(1)
        }
    }
    let fW2 = spawn {
        synchronized(rw.writeLock) {
            finished.fetchAdd(1)
        }
    }
    sleep(Duration.millisecond * 50)
    // Writers B and C are waiting for the write-lock now

    let fR2 = spawn {
        synchronized(rw.readLock) {
            finished.fetchAdd(1)
        }
    }
    sleep(Duration.millisecond * 50)
    // Reader D is waiting for the read-lock now

    holderRelease.dec()
    try {
        fHolder.get(Duration.second * 10)
        fW1.get(Duration.second * 10)
        fW2.get(Duration.second * 10)
        fR2.get(Duration.second * 10)
    } catch (e: TimeoutException) {
        println("error")
        return
    }
    if (finished.load() == 4) {
        println("ok")
    } else {
        println("error")
    }
}
