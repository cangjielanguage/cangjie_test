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

func h64(v: Int64): Int64 {
    var hasher = DefaultHasher()
    hasher.write(v)
    return hasher.finish()
}

func hStr(s: String): Int64 {
    var hasher = DefaultHasher()
    hasher.write(s)
    return hasher.finish()
}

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
class TestHasherFlood {
    @TestCase
    func linearIdentity(): Unit {
        let h0 = h64(0)
        @Expect(h64(1) - h0, 1)
        @Expect(h64(2) - h64(1), 1)
        @Expect(h64(3) - h64(2), 1)
    }

    @TestCase
    func crossRunConstant(): Unit {
        @Expect(h64(1000), -7046029254386352131)
    }

    @TestCase
    func collisionDegrade(): Unit {
        let base = timedGetsSeq(4096)
        let flooded = timedGets(0x0000_0000_0001_0000, 4096)
        @Expect(flooded > base * 2, true)
    }

    @TestCase
    func quadraticGrowth(): Unit {
        let flooded4k = timedGets(0x0000_0000_0001_0000, 4096)
        let flooded16k = timedGets(0x0000_0000_0001_0000, 16384)
        @Expect(flooded16k > flooded4k * 2, true)
    }

    @TestCase
    func collisionWindow(): Unit {
        let slow16 = timedGets(0x0000_0000_0001_0000, 4096)
        let fast32 = timedGets(0x0000_0001_0000_0000, 4096)
        @Expect(fast32 < slow16 / 2, true)
    }

    @TestCase
    func stringPositionSensitive(): Unit {
        let ab = hStr("ab")
        let ba = hStr("ba")
        let abc = hStr("abc")
        let acb = hStr("acb")
        @Expect(ab != ba, true)
        @Expect(abc != acb, true)
    }
}
