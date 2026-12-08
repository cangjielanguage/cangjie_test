/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: file_02_01_cz.txt
// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.io.*
import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_IO_FileStream_08_canWrite {
    @TestCase
    func case01(): Unit {

        var fileName = "file_02_01_cz.txt"
        var file1 = File(fileName, ReadWrite)
            // Scenario: File可写
        @Expect(file1.canWrite(), true)
        file1.close()
        var file2 = File(fileName, Read)
            // Scenario: File不可写
        @Expect(file2.canWrite(), false)
        file2.close()
    }
}
