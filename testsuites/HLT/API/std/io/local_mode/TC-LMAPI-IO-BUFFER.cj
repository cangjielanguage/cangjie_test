/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.io.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_IO_BUFFER {
    // init starts empty and write appends the payload bytes
    @TestCase
    func initAndWrite(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        @Expect(buffer.length, 0)
        let payload: Array<Byte> @local! = [10, 20, 30]
        buffer.write(payload)
        @Expect(buffer.length, 3)
    }

    // read fills the target and advances position over remainLength
    @TestCase
    func readAndPosition(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        let payload: Array<Byte> @local! = [10, 20, 30]
        buffer.write(payload)
        let out: Array<Byte> @local! = Array<Byte>(2, repeat: 0) @local!
        @Expect(buffer.read(out), 2)
        @Expect(out[0] == 10 && out[1] == 20)
        @Expect(buffer.remainLength, 1)
        @Expect(buffer.position, 2)
    }

    // seek rewinds and a full-size read drains the remaining byte
    @TestCase
    func seekAndDrain(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        let payload: Array<Byte> @local! = [10, 20, 30]
        buffer.write(payload)
        buffer.seek(Begin(0))
        let out2: Array<Byte> @local! = Array<Byte>(3, repeat: 0) @local!
        @Expect(buffer.read(out2), 3)
        @Expect(out2[2], 30)
    }

    // reserve keeps length and a plain (non-modal) write still appends
    @TestCase
    func reserveAndPlainWrite(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        let payload: Array<Byte> @local! = [10, 20, 30]
        buffer.write(payload)
        buffer.reserve(32)
        @Expect(buffer.length, 3)
        let plain: Array<Byte> = [40, 50]
        buffer.write(plain)
        @Expect(buffer.length, 5)
    }

    // the default init yields an empty buffer
    @TestCase
    func defaultInitEmpty(): Unit {
        let empty: ByteBuffer @local! = ByteBuffer() @local!
        @Expect(empty.length == 0)
    }
}
