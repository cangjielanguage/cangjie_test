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

@Test
class TestSpawnUncaught {
    @TestCase
    func spawnUncaughtGetAwakensAndHandlerCalledOnce(): Unit {
        let hits = Box(0)
        Thread.handleUncaughtExceptionBy({ t, e => hits.value += 1 })
        let f = spawn { throw IllegalArgumentException("uncaught-in-thread") }
        f.get()
        @Expect(hits.value, 1)
        @Expect(true, true)
    }
}
