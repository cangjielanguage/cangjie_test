/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// (host_win)EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (host_win)RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestFsFileDescriptor {
    @TestCase
    func fileDescriptorStableUniqueAcrossFiles(): Unit {
        let dir = "./hlt_fd_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/a.txt"
        File.writeTo(f, [65])
        let f1 = File(f, OpenMode.ReadWrite)
        let f2 = File(f, OpenMode.Read)
        let d1 = f1.fileDescriptor
        let d2 = f2.fileDescriptor
        @Expect(d1.fileHandle != d2.fileHandle, true)
        @Expect(d1.fileHandle, d1.fileHandle)
        @Expect(d1.fileHandle == d1.fileHandle, true)
        let ref = f1
        @Expect(ref.fileDescriptor.fileHandle == d1.fileHandle, true)
        f2.close()
        f1.close()
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func fileDescriptorZeroAfterClose(): Unit {
        let dir = "./hlt_fd_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/a.txt"
        File.writeTo(f, [65])
        let h = File(f, OpenMode.ReadWrite)
        let before = h.fileDescriptor.fileHandle
        @Expect(before != 0, true)
        h.close()
        @Expect(h.fileDescriptor.fileHandle, 0)
        let _ = removeIfExists(dir, recursive: true)
    }
}
