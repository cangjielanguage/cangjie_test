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
 * Stress test under fair mode: concurrent readers and writers must make
 * progress without deadlock or starvation.
 * Test API:
 *   - ReadWriteLock(fair: true)
 */

internal import std.sync.*
internal import std.collection.ArrayList

main(): Unit {
    let rw = ReadWriteLock(fair: true)
    let counter = AtomicInt64(0)
    const threads: Int64 = 8
    const loops: Int64 = 50
    let futs = ArrayList<Future<Unit>>()
    for (_ in 0..threads) {
        futs.add(spawn {
            for (_ in 0..loops) {
                synchronized(rw.readLock) {
                    counter.fetchAdd(1)
                }
                synchronized(rw.writeLock) {
                    counter.fetchSub(1)
                }
            }
        })
    }
    for (f in futs) {
        try {
            f.get(Duration.second * 30)
        } catch (e: TimeoutException) {
            println("error")
            return
        }
    }
    if (counter.load() == 0) {
        println("ok")
    } else {
        println("error")
    }
}
