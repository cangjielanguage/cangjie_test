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
public class Test_IO_FileStream_11_read_RefArray {
    @TestCase
    func case01(): Unit {

        var fs = File("./b/b_file_read.txt", ReadWrite)
        var fs1 = File("b_file_bcz.txt", ReadWrite)
        var fs3 = File("b_file_bcz_01.txt", Write)
        var b = Array<UInt8>(10, {i => 1})
        var b1 = Array<UInt8>(9, {i => 1})
        var b2 = Array<UInt8>(11, {i => 1})
        var b3 = Array<UInt8>(1, {i => 1})
        var readnum1 = fs.read(b)
        fs.seek(SeekPosition.Begin(0))
        var readnum2 = fs.read(b1)
        fs.seek(SeekPosition.Begin(0))
        var readnum3 = fs.read(b2)
        fs.seek(SeekPosition.Begin(0))
        var readnum4 = fs.read(b3)
        fs.seek(SeekPosition.Begin(0))
        var readnum6 = fs1.read(b)
            // Scenario: read的入参测试
        @Expect(readnum1, 10)
        @Expect(readnum2, 9)
        @Expect(readnum3, 10)
        @Expect(readnum4, 1)
        @Expect(readnum6, 0)
        fs.close()
        fs1.close()
        fs3.close()
    }
}
