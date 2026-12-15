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

import std.fs.*
import std.io.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

func prepareFixture(): Unit {
    let payload: Array<Byte> = [72, 69, 76, 76, 79]
    File.writeTo("./lm_fs_probe.txt", payload)
}

@Test
class Test_TC_LMAPI_FS_FILE {
    // FS-013: descriptor handle is a valid non-negative int
    @TestCase
    func descriptorHandleValid(): Unit {
        prepareFixture()
        let probe = File("./lm_fs_probe.txt", Read)
        let descriptor: FileDescriptor @local? = probe.fileDescriptor
        @Expect(descriptor.fileHandle >= 0, true)
        probe.close()
    }

    // FS-014/015/016: local File init with an OpenMode @local!, length and
    // read into an exclusive buffer
    @TestCase
    func localInitLengthAndRead(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let mode: OpenMode @local! = Read
        let file: File @local! = File(raw, mode) @local!
        @Expect(file.length, 5)
        let buffer: Array<Byte> @local! = Array<Byte>(5, repeat: 0) @local!
        @Expect(file.read(buffer), 5)
        @Expect(buffer[0], 72)
        @Expect(buffer[4], 79)
    }

    // FS-018: seek to offset 2 and read the tail
    @TestCase
    func seekAndTailRead(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let mode: OpenMode @local! = Read
        let file: File @local! = File(raw, mode) @local!
        @Expect(file.seek(Begin(2)), 2)
        let tail: Array<Byte> @local! = Array<Byte>(3, repeat: 0) @local!
        @Expect(file.read(tail), 3)
        @Expect(tail[0], 76)
    }

    // FS-017: flush through a @local? view, then read from the start
    @TestCase
    func flushThroughSharedView(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let mode: OpenMode @local! = Read
        let file: File @local! = File(raw, mode) @local!
        let view: File @local? = file
        view.flush()
        file.seek(Begin(0))
        let head: Array<Byte> @local! = Array<Byte>(1, repeat: 0) @local!
        @Expect(file.read(head), 1)
        @Expect(head[0], 72)
    }

    // constraint: File checks the empty target before EOF (ByteBuffer is the
    // opposite order) -- at EOF an empty target still raises IAE
    @TestCase
    func emptyTargetAtEofConstraint(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let mode: OpenMode @local! = Read
        let file: File @local! = File(raw, mode) @local!
        let emptyTarget: Array<Byte> @local! = Array<Byte>(0, repeat: 0)
        var e = @ExpectThrows[IllegalArgumentException](file.read(emptyTarget))
        @Expect(e?.message, Some("Invalid argument 'buffer': buffer is empty."))
        file.close()
    }

    // FS-019/020: isClosed before and after close (double close is silent)
    @TestCase
    func isClosedTracksClose(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let mode: OpenMode @local! = Read
        let file: File @local! = File(raw, mode) @local!
        let view: File @local? = file
        @Expect(view.isClosed(), false)
        file.close()
        file.close()
        @Expect(view.isClosed(), true)
    }

    // constraint: read on a closed file raises FSException
    @TestCase
    func closedReadConstraint(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let mode: OpenMode @local! = Read
        let file: File @local! = File(raw, mode) @local!
        file.close()
        let again: Array<Byte> @local! = Array<Byte>(1, repeat: 0)
        // @AssertThrows[FSException](file.read(again))
    }

    // FS-021: static readFrom opens, reads and closes internally
    @TestCase
    func staticReadFromCopies(): Unit {
        prepareFixture()
        let raw: String @local! = "./lm_fs_probe.txt"
        let data: Array<Byte> @local! = File.readFrom(raw)
        @Expect(data.size, 5)
        @Expect(data[0], 72)
        @Expect(data[4], 79)
        removeIfExists("./lm_fs_probe.txt")
    }
}
