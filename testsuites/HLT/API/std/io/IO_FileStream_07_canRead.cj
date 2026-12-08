/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: b file_02_01_cz.txt
// EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.io.*
import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_IO_FileStream_07_canRead {
    @TestCase
    func case01(): Unit {

        //If the Append file does not exist, a file is created. If the Append file does not exist, an exception is thrown.
        var file1 = File("./b/b_file_01_cz.txt", Append)
        var file2 = File("file_02_01_cz.txt", ReadWrite)
            // Scenario: File不可读
        @Expect(file1.canRead(), false)
            // Scenario: File可读
        @Expect(file2.canRead(), true)
        file1.close()
        file2.close()
    }
}
