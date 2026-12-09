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

import std.io.*
import std.unittest.*
import std.unittest.testmacro.*

func strOfR(b: Array<Byte>): String {
    String.fromUtf8(b)
}

@Test
class TestByteBufferReserveGrowth {
    @TestCase
    func reserveGrowthMathDocMatrix(): Unit {
        let bb = ByteBuffer(11)
        @Expect(bb.capacity, 11)
        bb.write("Hello World".toArray())
        bb.reserve(5)
        @Expect(bb.capacity, 16)
        bb.reserve(2)
        @Expect(bb.capacity, 16)
    }

    @TestCase
    func reserveGrowthFromDefault(): Unit {
        let bb = ByteBuffer()
        bb.write(Array<Byte>(32, repeat: 65))
        bb.reserve(1)
        @Expect(bb.capacity, 48)
    }

    @TestCase
    func reserveNegativeThrowsExact(): Unit {
        let bb = ByteBuffer(11)
        var msg = ""
        try {
            bb.reserve(-1)
        } catch (e: IllegalArgumentException) {
            msg = e.message
        }
        @Expect(msg, "Invalid argument 'additional': expected a non-negative value, got '-1'.")
    }

    @TestCase
    func reserveOverflowThrowsExact(): Unit {
        let bb = ByteBuffer(11)
        bb.write("Hello World".toArray())
        var msg = ""
        try {
            bb.reserve(Int64.Max - bb.capacity + 1)
        } catch (e: OverflowException) {
            msg = e.message
        }
        @Expect(msg, "Capacity overflow: the maximum value cannot exceed 'Int64 max'.")
    }

    @TestCase
    func writeAutoGrowsAndKeepsData(): Unit {
        let bb = ByteBuffer(4)
        bb.write("abcdefghij".toArray())
        @Expect(strOfR(bb.bytes()), "abcdefghij")
        @Expect(bb.capacity >= 10, true)
    }

    @TestCase
    func zeroCapacityAdapts(): Unit {
        let bb = ByteBuffer(0)
        @Expect(bb.capacity, 0)
        bb.write("x".toArray())
        @Expect(strOfR(bb.bytes()), "x")
        @Expect(bb.capacity >= 1, true)
    }
}
