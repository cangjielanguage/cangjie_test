/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output --mock=off %cmp_utest_opt --experimental --enable-local-mode
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.io.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestLocalFace {
    @TestCase
    func exclaveInitWriteReadSeek(): Unit {
        let stream: ByteBuffer @local! = ByteBuffer() @local!
        let data: Array<Byte> @local! = [65, 66]
        stream.write(data)
        stream.seek(SeekPosition.Begin(0))
        let buffer: Array<Byte> @local! = [0, 0]
        let bytesRead = stream.read(buffer)
        @Expect(bytesRead, 2)
        @Expect(buffer[0], 65)
        @Expect(buffer[1], 66)
    }

    @TestCase
    func exclaveReadToEnd(): Unit {
        let stream2: ByteBuffer @local! = ByteBuffer() @local!
        let d2: Array<Byte> @local! = [72, 73, 74]
        stream2.write(d2)
        let all: Array<Byte> @local! = readToEnd(stream2)
        @Expect(all.size, 3)
        @Expect(all[0], 72)
    }

    @TestCase
    func exclaveReserve(): Unit {
        let stream3: ByteBuffer @local! = ByteBuffer() @local!
        stream3.reserve(64)
    }

    @TestCase
    func exclaveInitWithCapacity(): Unit {
        let stream4: ByteBuffer @local! = ByteBuffer(32) @local!
        let d4: Array<Byte> @local! = [77, 78]
        stream4.write(d4)
        stream4.seek(SeekPosition.Begin(0))
        let r4: Array<Byte> @local! = [0, 0]
        let k4 = stream4.read(r4)
        @Expect(k4, 2)
        @Expect(r4[0], 77)
    }

    @TestCase
    func exclaveNegativeCapacityThrowsIae(): Unit {
        var shape = "NO-THROW"
        try {
            let bad: ByteBuffer @local! = ByteBuffer(-1) @local!
            println("OBS exclave-neg: created")
        } catch (e: IllegalArgumentException) {
            shape = "IAE"
        }
        @Expect(shape, "IAE")
    }

    @TestCase
    func exclaveHeapArrayWrite(): Unit {
        let stream5: ByteBuffer @local! = ByteBuffer() @local!
        let heapData: Array<Byte> = [87, 88]
        stream5.write(heapData)
        stream5.seek(SeekPosition.Begin(0))
        let rb: Array<Byte> @local! = [0, 0]
        let k5 = stream5.read(rb)
        @Expect(k5, 2)
        @Expect(rb[0], 87)
        @Expect(rb[1], 88)
    }
}
