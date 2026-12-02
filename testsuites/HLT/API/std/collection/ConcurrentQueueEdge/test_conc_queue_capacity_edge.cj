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

import std.collection.*
import std.collection.concurrent.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestConcurrentQueueCapacityEdge {
    @TestCase
    func abqCap0Rejected(): Unit {
        var initThrew = false
        try {
            let q0 = ArrayBlockingQueue<Int64>(0)
            let _ = q0.tryAdd(1)
        } catch (e: IllegalArgumentException) {
            initThrew = true
        }
        @Expect(initThrew, true)
    }

    @TestCase
    func lbqCap0Rejected(): Unit {
        var initThrew = false
        try {
            let l0 = LinkedBlockingQueue<Int64>(0)
            let _ = l0.tryAdd(1)
        } catch (e: IllegalArgumentException) {
            initThrew = true
        }
        @Expect(initThrew, true)
    }
}
