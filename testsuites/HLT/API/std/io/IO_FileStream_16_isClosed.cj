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
public class Test_IO_FileStream_16_isClosed {
    @TestCase
    func case01(): Unit {

        var fs = File("./b/b_file_write.txt", ReadWrite)
        fs.close()
        var fs1 = File("b_file_bcz.txt", ReadWrite)
        fs1.close()
        var fs2 = File("b_file_bcz_01.txt", Write)
            // Scenario: File调用isClosed测试
        @Expect(fs.isClosed(), true)
        @Expect(fs1.isClosed(), true)
            // Scenario: File调用isClosed测试
        @Expect(fs2.isClosed(), false)
        fs2.close()
    }
}
