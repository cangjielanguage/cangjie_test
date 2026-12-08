/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: test_fj.txt test_fj_notnull.txt
// EXEC: mkdir -p a/b
// EXEC: mkdir dir
// EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.posix.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_os_isReg_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: 常规文件
        @Expect(isReg("test_fj.txt"), true)
            // Scenario: 非常规文件
        @Expect(isReg("./test_dir"), false)
        @Expect(isReg("./test_notexists"), false)
            // Scenario: 非常规文件2
        @Expect(isReg("a/b"), false)
    }
}
