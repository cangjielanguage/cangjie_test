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
 * Test description: Spawn threads that use ThreadLocal variables and keep the
 * returned Future objects alive, verifying values stay correct while the
 * Future of a terminated thread is retained (the scenario where the
 * thread-local map of a terminated thread must be released on exit).
 * Test API:
 *      public get(): ?T
 *      public set(value: ?T): Unit
 *      spawn / Future.get
 * Case origin: fix/issue-1357 (clear thread-local map on thread exit)
 */

import std.collection.*

main(): Int64 {
    let stable = ThreadLocal<Int64>()
    stable.set(100)

    let rounds: Int64 = 100
    let perRound: Int64 = 10
    for (r in 0..rounds) {
        let futures = ArrayList<Future<Int64>>()
        for (i in 0..perRound) {
            let fut = spawn {
                let tl = ThreadLocal<Int64>()
                tl.set(r * perRound + i)
                (tl.get() ?? -1)
            }
            futures.add(fut)
        }
        for (i in 0..perRound) {
            if (futures[i].get() != r * perRound + i) {
                return 1
            }
        }
    }

    if (stable.get() != Some(100)) {
        return 2
    }

    let reuse = ThreadLocal<Int64>()
    let fut2 = spawn {
        reuse.set(1)
        reuse.set(None)
        reuse.set(2)
        reuse.get()
    }
    if (fut2.get() != Some(2)) {
        return 3
    }

    let fut3 = spawn {
        let tl = ThreadLocal<Array<UInt8>>()
        tl.set(Array<UInt8>(16, repeat: 0u8))
        (tl.get() ?? Array<UInt8>(0, repeat: 0u8)).size
    }
    if (fut3.get() != 16) {
        return 4
    }

    return 0
}
