/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan res2 lock
// ASSERT: scan res3 lock

import std.sync.{ReentrantReadWriteMutex, ReadWriteMutexMode, SyncCounter}

main(): Int64 {
    let rwm = ReentrantReadWriteMutex(mode: Fair)

    // Hold the write lock so that both waiters enter the wait queues.
    let w1Locked = SyncCounter(1)
    let releaseW1 = SyncCounter(1)
    spawn {
        rwm.writeMutex.lock()
        w1Locked.dec()
        releaseW1.waitUntilZero()
        rwm.writeMutex.unlock()
    }
    w1Locked.waitUntilZero()

    let done = SyncCounter(2)

    let w2Started = SyncCounter(1)
    spawn {
        w2Started.dec()
        rwm.writeMutex.lock()
        println("res2 lock")
        rwm.writeMutex.unlock()
        done.dec()
    }
    w2Started.waitUntilZero()

    let r3Started = SyncCounter(1)
    spawn {
        r3Started.dec()
        rwm.readMutex.lock()
        println("res3 lock")
        rwm.readMutex.unlock()
        done.dec()
    }
    r3Started.waitUntilZero()

    // Give both waiters time to enter the wait queues before releasing the write lock.
    sleep(Duration.millisecond * 100)
    releaseW1.dec()

    // Both the waiting writer and the waiting reader must eventually make progress.
    done.waitUntilZero()
    return 0
}
