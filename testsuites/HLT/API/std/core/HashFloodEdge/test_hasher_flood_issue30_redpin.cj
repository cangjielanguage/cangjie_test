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
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

func timedGets(stride: Int64, n: Int64): Int64 {
    let hm = HashMap<Int64, Int64>()
    for (i in 0..n) { hm.add(stride * i + 7, i) }
    let t = MonoTime.now()
    var hit = 0
    for (i in 0..n) {
        if (hm.get(stride * i + 7).isSome()) { hit += 1 }
    }
    @Expect(hit, n)
    return (MonoTime.now() - t).toMilliseconds()
}

func timedGetsSeq(n: Int64): Int64 {
    let hm = HashMap<Int64, Int64>()
    for (i in 0..n) { hm.add(i, i) }
    let t = MonoTime.now()
    var hit = 0
    for (i in 0..n) {
        if (hm.get(i).isSome()) { hit += 1 }
    }
    @Expect(hit, n)
    return (MonoTime.now() - t).toMilliseconds()
}

@Test
class TestIssue30RedPin {
    @TestCase
    func issue30FloodBounded(): Unit {
        let base = timedGetsSeq(4096)
        let flooded = timedGets(0x0000_0000_0001_0000, 4096)
        @Expect(flooded <= base * 2, true)
    }
}
