/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: b
// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.io.*
import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_IO_FileStream_12_read_byteArray_offset_length {
    @TestCase
    func case01(): Unit {

        var fs = File("./b/b_file_read.txt", ReadWrite)
        var fs1 = File("b_file_bcz.txt", ReadWrite)
        var fs2 = File("b_file_bcz_01.txt", Write)
        var b = Array<UInt8>(20, {i => 1})
        var readnum2 = fs.read(b.slice(0, 15))
        fs.seek(SeekPosition.Begin(0))
        var readnum3 = fs.read(b.slice(0, 1))
        fs.seek(SeekPosition.Begin(0))
        var readnum4 = fs.read(b.slice(0, 5))
        fs.seek(SeekPosition.Begin(0))
        var readnum5 = fs.read(b.slice(0, 10))
            // Scenario: read的入参测试
        @Expect(readnum2, 10)
        @Expect(readnum3, 1)
        @Expect(readnum4, 5)
        @Expect(readnum5, 10)
        fs.close()
        fs1.close()
        fs2.close()
    }
}
