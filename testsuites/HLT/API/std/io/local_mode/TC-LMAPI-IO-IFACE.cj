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
class Test_TC_LMAPI_IO_IFACE {
    // IO-009/010: interface dispatch through OutputStream @local!
    @TestCase
    func outputInterfaceDispatch(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        let output: OutputStream @local! = buffer
        let payload: Array<Byte> @local! = [10, 20, 30]
        output.write(payload)
        @Expect(buffer.length, 3)
    }

    // IO-009/010: interface dispatch through InputStream @local!
    @TestCase
    func inputInterfaceDispatch(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        let payload: Array<Byte> @local! = [10, 20, 30]
        buffer.write(payload)
        let input: InputStream @local! = buffer
        let out: Array<Byte> @local! = Array<Byte>(2, repeat: 0) @local!
        @Expect(input.read(out), 2)
        @Expect(out[0], 10)
        @Expect(out[1], 20)
    }

    // IO-011/012/013/014: Seekable dispatch; length read recovers position
    @TestCase
    func seekableDispatch(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        let payload: Array<Byte> @local! = [10, 20, 30]
        buffer.write(payload)
        let input: InputStream @local! = buffer
        let out: Array<Byte> @local! = Array<Byte>(2, repeat: 0) @local!
        input.read(out)
        let stream: Seekable @local! = buffer
        @Expect(stream.position, 2)
        @Expect(stream.length, 3)
        @Expect(stream.position, 2)
        @Expect(stream.seek(Begin(1)), 1)
        @Expect(stream.remainLength, 2)
    }

    // constraint: non-EOF stream + empty target raises IllegalArgumentException
    @TestCase
    func emptyTargetConstraint(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        let payload: Array<Byte> @local! = [10, 20, 30]
        buffer.write(payload)
        let t: Array<Byte> @local! = Array<Byte>(0, repeat: 0)
        var e = @ExpectThrows[IllegalArgumentException](buffer.read(t))
        @Expect(e?.message, Some("The buffer is empty."))
    }

    // constraint: reserve takes additional bytes, negative raises IAE
    @TestCase
    func negativeReserveConstraint(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        var e2 = @ExpectThrows[IllegalArgumentException](buffer.reserve(-1))
        @Expect(e2?.message, Some("The additional must be greater than or equal to 0."))
    }

    // constraint: negative capacity raises IAE
    @TestCase
    func negativeCapacityConstraint(): Unit {
        var e3 = @ExpectThrows[IllegalArgumentException](ByteBuffer(-1))
        @Expect(e3?.message, Some("Invalid argument 'capacity': expected a non-negative value, got '-1'."))
    }

    // constraint: seek before start raises IOException
    @TestCase
    func seekBeforeStartConstraint(): Unit {
        let buffer: ByteBuffer @local! = ByteBuffer(4) @local!
        var e4 = @ExpectThrows[IOException](buffer.seek(Begin(-1)))
        @Expect(e4?.message, Some("Can't move the position before the beginning of the stream."))
    }

    // EOF-first ordering: empty buffer + empty target returns 0 (not IAE)
    @TestCase
    func eofFirstOrdering(): Unit {
        let emptyBuf: ByteBuffer @local! = ByteBuffer() @local!
        let emptyTarget: Array<Byte> @local! = Array<Byte>(0, repeat: 0) @local!
        @Expect(emptyBuf.read(emptyTarget), 0)
    }

    // IO-008: readToEnd from offset 1 on a fresh buffer
    @TestCase
    func readToEndFromOffset(): Unit {
        let rt: ByteBuffer @local! = ByteBuffer(4) @local!
        let rp: Array<Byte> @local! = [10, 20, 30]
        rt.write(rp)
        rt.seek(Begin(1))
        let data: Array<Byte> @local! = readToEnd(rt)
        @Expect(data.size, 2)
        @Expect(data[0], 20)
        @Expect(data[1], 30)
    }
}
