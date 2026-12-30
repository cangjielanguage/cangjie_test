/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %n.%suffix
// EXEC: %run %run_opt %n.%suffix

/*
 * Test description: Simulate a long-lived worker thread that repeatedly creates
 * short-lived ThreadLocal variables and clears them with set(None). Heavy
 * set/get/remove churn exercises tombstone slot reuse in the underlying
 * ThreadLocalMap, ensuring values stay correct and data of long-lived
 * ThreadLocal variables is not affected.
 * Test API:
 *      public get(): ?T
 *      public set(value: ?T): Unit
 * Case origin: fix/issue-1633 (ThreadLocalMap.resize unbounded growth)
 */

main(): Int64 {
    let stable = ThreadLocal<Int64>()
    stable.set(100)

    let rounds: Int64 = 500
    let perRound: Int64 = 200
    for (r in 0..rounds) {
        let locals = Array<ThreadLocal<Int64>>(perRound, {_: Int64 => ThreadLocal<Int64>()})
        for (i in 0..perRound) {
            locals[i].set(i)
        }
        for (i in 0..perRound) {
            if (locals[i].get() != Some(i)) {
                return 1
            }
        }
        for (i in 0..perRound) {
            locals[i].set(None)
        }
        for (i in 0..perRound) {
            if (locals[i].get() != None) {
                return 2
            }
        }
    }

    if (stable.get() != Some(100)) {
        return 3
    }

    let reuse = ThreadLocal<Int64>()
    reuse.set(1)
    reuse.set(None)
    reuse.set(2)
    if (reuse.get() != Some(2)) {
        return 4
    }
    reuse.set(None)
    if (reuse.get() != None) {
        return 5
    }

    return 0
}
