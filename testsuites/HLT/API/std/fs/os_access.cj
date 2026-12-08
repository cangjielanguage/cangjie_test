/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: test_fj.txt test_fj_notnull.txt
// (!target_win) EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// (!target_win) RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.posix.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_os_access {
    @TestCase
    func case01(): Unit {

            // Scenario: access()函数入参是已存在，但内容为空的文件
        @Expect(access("test_fj.txt", Int32(4)), Int32(0))
        @Expect(access("test_fj.txt", Int32(2)), Int32(0))
        @Expect(access("test_fj.txt", Int32(1)), Int32(-1))
        @Expect(access("test_fj.txt", Int32(0)), Int32(0))
            // Scenario: access()函数入参是不存在的文件
        @Expect(access("test_fj1.txt", Int32(4)), Int32(-1))
        @Expect(access("test_fj1.txt", Int32(2)), Int32(-1))
        @Expect(access("test_fj1.txt", Int32(1)), Int32(-1))
        @Expect(access("test_fj1.txt", Int32(0)), Int32(-1))
            // Scenario: access()函数入参文件是空路径
        @Expect(access("", Int32(4)), Int32(-1))
        @Expect(access("", Int32(2)), Int32(-1))
        @Expect(access("", Int32(1)), Int32(-1))
        @Expect(access("", Int32(0)), Int32(-1))
            // Scenario: access()函数入参是存在的文件，且文件内容不为空
        @Expect(access("test_fj_notnull1.txt", Int32(4)), Int32(-1))
        @Expect(access("test_fj_notnull1.txt", Int32(2)), Int32(-1))
        @Expect(access("test_fj_notnull1.txt", Int32(1)), Int32(-1))
        @Expect(access("test_fj_notnull1.txt", Int32(0)), Int32(-1))
    }
}
