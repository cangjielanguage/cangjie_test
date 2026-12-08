/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: a
// EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.posix.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_os_isDir_path_mode {
    @TestCase
    func case01(): Unit {

            // Scenario: isDir入参测试
        @Expect(isDir("./a"), true)
            // Scenario: isDir入参测试
        @Expect(isDir("./a/213456.txt"), false)
    }
}
