/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source code is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-stdx-unittest-concurrent %cmp_opt %f -o %output %cmp_utest_opt %enableO2
// RUN-EXEC-PIPE: %export cjHeapSize=16gb && %set_stdx_path %run %run_opt %output %run_args %run_utest_opt --no-color | compare %f
// ASSERT: scan PASSED: 1

import stdx.unittest.concurrent.*
import std.collection.concurrent.ConcurrentLinkedQueue

struct Data <: Equatable<Data> {
    Data(let v: Box<Int64>) {}

    public operator func ==(other: Data): Bool {
        v.value == other.v.value
    }
}

@Test
func testQueueSerializable(): Unit {
    // The queue race used to crash the process (use-after-free through the
    // concurrently removed Box) or break serializability; the fixed queue must
    // complete the run serializably.
    let result = scenario("queue_serializable_bug")
        .consistencyModel(Serializability)
        .withState { => ConcurrentLinkedQueue<Data>() }
        .actorWithOps([
            operation("add1", { queue => queue.add(Data(Box(1))) }),
            operation("peek", { queue => queue.peek() }),
            operation("add3", { queue => queue.add(Data(Box(3))) }),
        ])
        .actorWithOps([
            operation("remove", { queue => queue.remove() }),
            operation("peek", { queue => queue.peek() }),
            operation("remove", { queue => queue.remove() }),
        ])
        .iterations(50000)
        .build()
        .run()

    if (!result.passed) {
        println(result.report())
        for (v in result.consistencyValidations) {
            println(v.report())
        }
    }
    @Assert(result.passed)
}
