/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: test_fj.txt test_fj_notnull.txt
// (not Windows) EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// (not Windows) RUN-EXEC: rm -rf a/b; mkdir -p a/b
// (not Windows) RUN-EXEC: rm -rf dir; mkdir dir
// (not Windows) RUN-EXEC: rm -rf testlink && ln -s test_fj.txt testlink
// (not Windows) RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.posix.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_os_isLink_01 {
    @TestCase
    func case01(): Unit {

            // Scenario: 是Link
        @Expect(isLnk("testlink"), true)

            // Scenario: 非Link
        @Expect(isLnk("../test_dir"), false)
        @Expect(isLnk("test_fj.txt"), false)
        @Expect(isLnk("../test_notexists"), false)
            // Scenario: 非Link
        @Expect(isLnk("a/b"), false)
    }
}
