/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: a
// (not Windows) EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// (not Windows) EXEC: mkfifo test_fifo
// (not Windows) RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.posix.*
import std.unittest.*
import std.unittest.testmacro.*

//func isFIFO(path: String, mode: Int32): Bool
@Test
public class Test_os_isFIFO_path_mode {
    @TestCase
    func case01(): Unit {

            // Scenario: isFIFO入参测试
        @Expect(isFIFO("./test_fifo"), true)

            // Scenario: isFIFO入参测试
        @Expect(isFIFO("./a"), false)
    }
}
